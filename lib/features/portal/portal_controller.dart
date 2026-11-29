import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/config/app_config.dart';
import '../../core/config/menu_config.dart';
import '../../core/navigation/link_policy.dart';
import '../../core/navigation/portal_shortcut.dart';
import '../../services/connectivity_service.dart';
import '../../services/link_launcher_service.dart';
import '../error/error_kind.dart';
import 'back_navigation.dart';

/// Resultado de um pedido de navegação.
enum NavigationOutcome {
  /// O endereço carrega no WebView.
  loadInApp,

  /// O endereço foi aberto em outro app (Zoom, navegador, discador...).
  openedOutsideApp,

  /// Nenhum app conseguiu abrir o endereço.
  failedToOpen,
}

/// Estado da tela do portal (ChangeNotifier).
///
/// Guarda apenas informações de navegação e carregamento: progresso,
/// endereço atual, aba ativa, erro e a referência ao WebView. Não guarda
/// conteúdo das páginas nem dados digitados.
class PortalController extends ChangeNotifier {
  /// [linkLauncher] e [connectivity] podem ser substituídos nos testes.
  PortalController({
    this._linkLauncher = const LinkLauncherService(),
    this._connectivity = const ConnectivityService(),
  });

  /// Tempo de carregamento a partir do qual o aviso de lentidão aparece.
  static const Duration slowLoadThreshold = Duration(seconds: 15);

  final LinkLauncherService _linkLauncher;
  final ConnectivityService _connectivity;
  InAppWebViewController? _webViewController;
  StreamSubscription<bool>? _networkSubscription;
  Timer? _slowLoadTimer;

  double _progress = 0;
  bool _isLoading = true;

  /// Se há um carregamento em andamento com o cronômetro de lentidão ativo.
  bool _loadTracked = false;
  bool _isSlow = false;
  Uri? _currentUrl;
  Uri? _lastRequestedUrl;
  int _selectedIndex = 0;
  PortalErrorKind? _error;
  bool _errorInCurrentLoad = false;
  int _webViewGeneration = 0;

  /// Progresso do carregamento, de 0.0 a 1.0.
  double get progress => _progress;

  /// Se há uma página carregando.
  bool get isLoading => _isLoading;

  /// Se o carregamento atual passou de [slowLoadThreshold].
  bool get isSlow => _isSlow;

  /// Erro exibido no momento, ou `null`.
  PortalErrorKind? get error => _error;

  /// Endereço da página exibida.
  Uri? get currentUrl => _currentUrl;

  /// Índice da aba marcada no menu.
  int get selectedIndex => _selectedIndex;

  /// Se a página atual é uma tela de login da instituição.
  bool get isOnLoginPage =>
      isLoginPage(_currentUrl, institutionDomain: MenuConfig.institutionDomain);

  /// Número que muda a cada recriação do WebView (usado como chave do widget).
  int get webViewGeneration => _webViewGeneration;

  /// Endereço aberto por um WebView recriado: a última página vista.
  Uri get restoreUrl =>
      _currentUrl ?? _lastRequestedUrl ?? Uri.parse(AppConfig.portalHomeUrl);

  /// Controlador do WebView nativo.
  InAppWebViewController? get webViewController => _webViewController;

  // ---------------------------------------------------------------------
  // Conectividade
  // ---------------------------------------------------------------------

  /// Começa a acompanhar a rede e, se o celular estiver sem rede, exibe o
  /// erro "sem internet" imediatamente (RF09).
  Future<void> start() async {
    _networkSubscription = _connectivity.onNetworkChanged.listen(
      _onNetworkChanged,
    );
    if (!await _connectivity.hasNetwork()) {
      _showError(PortalErrorKind.noInternet);
    }
  }

  /// Quando a rede volta após o erro "sem internet", tenta de novo.
  void _onNetworkChanged(bool connected) {
    if (connected && _error == PortalErrorKind.noInternet) retry();
  }

  /// Recarrega a última página pedida ("Tentar novamente").
  ///
  /// Retorna `false` se o celular continua sem rede. A tela de erro
  /// permanece até a página carregar com sucesso.
  Future<bool> retry() async {
    if (!await _connectivity.hasNetwork()) {
      _showError(PortalErrorKind.noInternet);
      return false;
    }
    final url = _lastRequestedUrl ?? Uri.parse(AppConfig.portalHomeUrl);
    await _webViewController?.loadUrl(
      urlRequest: URLRequest(url: WebUri.uri(url)),
    );
    return true;
  }

  // ---------------------------------------------------------------------
  // Carregamento e erros
  // ---------------------------------------------------------------------

  /// Guarda o controlador do WebView quando ele é criado.
  void attachWebView(InAppWebViewController controller) {
    _webViewController = controller;
  }

  /// O WebView começou a carregar uma página.
  ///
  /// No Android, este evento só chega quando o servidor começa a responder;
  /// o início do carregamento também é detectado em [onProgressChanged].
  void onLoadStarted(Uri? url) {
    _logNavigation('carregando', url);
    if (url != null) _lastRequestedUrl = url;
    // Não reinicia um carregamento já iniciado pelo progresso.
    if (!_loadTracked) _beginLoading();
    notifyListeners();
  }

  /// O WebView informou o progresso (0 a 100).
  ///
  /// Um progresso abaixo de 100 sem carregamento em andamento indica o
  /// início de uma nova página.
  void onProgressChanged(int percent) {
    if (!_loadTracked && percent < 100) _beginLoading();

    final value = percent.clamp(0, 100) / 100;
    // Só notifica quando o valor muda.
    if (value == _progress) return;
    _progress = value;
    notifyListeners();
  }

  /// Inicia um carregamento: mostra a barra de progresso e liga o
  /// cronômetro de lentidão. Um erro já exibido continua na tela.
  void _beginLoading() {
    _isLoading = true;
    _progress = 0;
    _errorInCurrentLoad = false;
    _restartSlowLoadTimer();
    _loadTracked = true;
  }

  /// O WebView terminou de carregar a página.
  ///
  /// O Android chama este evento mesmo quando a página falha; por isso o
  /// erro só é removido se o carregamento não teve erro.
  void onLoadFinished(Uri? url) {
    _isLoading = false;
    _progress = 1;
    _cancelSlowLoadTimer();
    if (!_errorInCurrentLoad) _error = null;
    notifyListeners();
  }

  /// O WebView informou um erro de rede (RF03).
  ///
  /// Só erros da página principal são considerados; erros de recursos
  /// internos (imagens, vídeos incorporados) são ignorados.
  Future<void> onWebError({
    required bool isMainFrame,
    required WebResourceErrorType type,
  }) async {
    if (!isMainFrame) return;
    final kind = classifyWebError(
      type,
      hasNetwork: await _connectivity.hasNetwork(),
    );
    if (kind != null) _showError(kind);
  }

  /// O servidor respondeu com um código HTTP de erro (RF03).
  void onHttpError({required bool isMainFrame, required int? statusCode}) {
    if (!isMainFrame) return;
    final kind = classifyHttpError(statusCode);
    if (kind != null) _showError(kind);
  }

  /// Exibe a tela de erro do tipo [kind] e encerra o carregamento.
  void _showError(PortalErrorKind kind) {
    if (kDebugMode) debugPrint('[Portal] erro exibido: ${kind.name}');
    _error = kind;
    _errorInCurrentLoad = true;
    _isLoading = false;
    _isSlow = false;
    _cancelSlowLoadTimer();
    notifyListeners();
  }

  /// O processo que desenha as páginas caiu.
  ///
  /// Descarta o WebView atual e muda [webViewGeneration], o que faz a tela
  /// criar um novo WebView na última página vista.
  void onRenderProcessGone() {
    if (kDebugMode) debugPrint('[Portal] WebView caiu; recriando');
    _webViewController = null;
    _webViewGeneration++;
    _isLoading = true;
    _progress = 0;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Aviso de lentidão
  // ---------------------------------------------------------------------

  /// Liga o cronômetro que exibe o aviso de lentidão.
  void _restartSlowLoadTimer() {
    _cancelSlowLoadTimer();
    _slowLoadTimer = Timer(slowLoadThreshold, () {
      if (!_isLoading || _error != null) return;
      _isSlow = true;
      notifyListeners();
    });
  }

  /// Desliga o cronômetro e esconde o aviso de lentidão.
  void _cancelSlowLoadTimer() {
    _loadTracked = false;
    _slowLoadTimer?.cancel();
    _slowLoadTimer = null;
    _isSlow = false;
  }

  // ---------------------------------------------------------------------
  // Navegação
  // ---------------------------------------------------------------------

  /// O endereço exibido mudou: atualiza a aba marcada no menu (RF06).
  ///
  /// Em páginas que não pertencem a nenhum atalho, a aba anterior continua
  /// marcada.
  void onUrlChanged(Uri? url) {
    if (url == null || url == _currentUrl) return;
    _currentUrl = url;

    final index = destinationIndexFor(
      url,
      primary: MenuConfig.primary,
      more: MenuConfig.more,
    );
    if (index != null) _selectedIndex = index;

    notifyListeners();
  }

  /// Abre um atalho do menu (RF06), dentro ou fora do app conforme o
  /// domínio.
  Future<NavigationOutcome> openShortcut(Uri url) async {
    if (decideLinkTarget(url) == LinkTarget.outsideApp) {
      return await _linkLauncher.openOutsideApp(url)
          ? NavigationOutcome.openedOutsideApp
          : NavigationOutcome.failedToOpen;
    }
    await _webViewController?.loadUrl(
      urlRequest: URLRequest(url: WebUri.uri(url)),
    );
    return NavigationOutcome.loadInApp;
  }

  /// Recarrega a página atual.
  Future<void> reload() async => _webViewController?.reload();

  /// Trata o botão "voltar" (RF01).
  ///
  /// Retorna `true` se voltou uma página no WebView, ou `false` se não há
  /// histórico (a tela então pergunta se o usuário quer sair).
  Future<bool> tryGoBackInWebView() async {
    final webView = _webViewController;
    final canGoBack = webView != null && await webView.canGoBack();

    switch (decideBackAction(webViewCanGoBack: canGoBack)) {
      case BackAction.goBackInWebView:
        await webView!.goBack();
        return true;
      case BackAction.confirmExit:
        return false;
    }
  }

  /// Decide se uma navegação acontece no WebView ou fora do app (RF08).
  ///
  /// Só a página principal é avaliada; conteúdos incorporados (iframes)
  /// sempre carregam. Endereços externos são abertos em outro app e a
  /// navegação no WebView é cancelada.
  Future<NavigationOutcome> onNavigationRequested(
    Uri? url, {
    required bool isMainFrame,
  }) async {
    if (url == null || !isMainFrame) return NavigationOutcome.loadInApp;
    if (decideLinkTarget(url) == LinkTarget.inApp) {
      // Guarda o endereço para o "Tentar novamente".
      _lastRequestedUrl = url;
      return NavigationOutcome.loadInApp;
    }

    _logNavigation('abrindo fora do app', url);
    final opened = await _linkLauncher.openOutsideApp(url);

    // Encerra um carregamento em andamento, para a barra não ficar presa.
    if (_isLoading) onLoadFinished(url);

    return opened
        ? NavigationOutcome.openedOutsideApp
        : NavigationOutcome.failedToOpen;
  }

  /// Escreve no console, apenas em modo debug, o endereço visitado (sem os
  /// parâmetros após "?", que podem conter tokens).
  void _logNavigation(String action, Uri? url) {
    if (!kDebugMode || url == null) return;
    debugPrint('[Portal] $action ${url.scheme}://${url.host}${url.path}');
  }

  @override
  void dispose() {
    _webViewController = null;
    _networkSubscription?.cancel();
    _slowLoadTimer?.cancel();
    super.dispose();
  }
}
