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

/// Resultado de um pedido de navegação (RF08).
enum NavigationOutcome {
  /// Endereço do portal: o WebView carrega normalmente.
  loadInApp,

  /// Endereço entregue a outro app (ex.: Zoom, navegador, discador).
  openedOutsideApp,

  /// Nenhum app instalado conseguiu abrir o endereço.
  failedToOpen,
}

/// Estado da tela do portal (padrão ChangeNotifier).
///
/// Guarda SOMENTE informações de navegação e carregamento: progresso,
/// endereço atual, erro e a referência ao controlador nativo do WebView.
/// Nunca guarda conteúdo de páginas, formulários ou credenciais (RNF01).
///
/// Separar este estado da tela (widget) traz duas vantagens:
/// 1. a lógica pode ser testada sem um WebView real (ver test/);
/// 2. só os widgets que dependem de um dado específico são redesenhados
///    quando ele muda (ex.: a barra de progresso), e o WebView não.
class PortalController extends ChangeNotifier {
  /// Os serviços (parâmetros `linkLauncher:` e `connectivity:`) são
  /// trocados nos testes por versões falsas. `this._x` usa os "parâmetros
  /// nomeados privados" do Dart 3.10+: quem chama escreve sem o `_`.
  PortalController({
    this._linkLauncher = const LinkLauncherService(),
    this._connectivity = const ConnectivityService(),
  });

  /// Tempo sem terminar de carregar a partir do qual o aviso de lentidão
  /// aparece. Lentidão NÃO é erro: a página continua carregando.
  static const Duration slowLoadThreshold = Duration(seconds: 15);

  final LinkLauncherService _linkLauncher;
  final ConnectivityService _connectivity;
  InAppWebViewController? _webViewController;
  StreamSubscription<bool>? _networkSubscription;
  Timer? _slowLoadTimer;

  double _progress = 0;
  bool _isLoading = true;

  /// Se há um carregamento sendo ACOMPANHADO (cronômetro de lentidão
  /// rodando). Difere de [_isLoading], que começa `true` só para a barra
  /// aparecer logo ao abrir o app, antes de qualquer sinal do WebView.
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

  /// Se há uma página carregando neste momento.
  bool get isLoading => _isLoading;

  /// Se o carregamento atual passou de [slowLoadThreshold].
  bool get isSlow => _isSlow;

  /// Erro exibido no momento, ou `null` se a página está ok (RF03).
  PortalErrorKind? get error => _error;

  /// Página exibida no momento (só o endereço; nunca o conteúdo).
  Uri? get currentUrl => _currentUrl;

  /// Aba do menu nativo que deve aparecer marcada (RF06).
  int get selectedIndex => _selectedIndex;

  /// Se a página atual é uma tela de login da instituição.
  bool get isOnLoginPage =>
      isLoginPage(_currentUrl, institutionDomain: MenuConfig.institutionDomain);

  /// "Geração" do WebView: muda quando ele precisa ser recriado após uma
  /// queda (ver [onRenderProcessGone]). A tela usa este número como chave.
  int get webViewGeneration => _webViewGeneration;

  /// Endereço que um WebView recriado deve abrir: a última página vista.
  Uri get restoreUrl =>
      _currentUrl ?? _lastRequestedUrl ?? Uri.parse(AppConfig.portalHomeUrl);

  /// Controlador nativo do WebView. Usado para voltar no histórico (RF01),
  /// abrir os atalhos do menu (RF06) e tentar de novo após erros (RF03).
  InAppWebViewController? get webViewController => _webViewController;

  // ---------------------------------------------------------------------
  // Inicialização e conectividade (RF09, RF03)
  // ---------------------------------------------------------------------

  /// Começa a acompanhar a rede e verifica a conexão ao abrir o app (RF09).
  ///
  /// A verificação NÃO atrasa o carregamento do portal (RNF03): o WebView
  /// já começa a carregar em paralelo. Ela só serve para, se não houver
  /// rede, mostrar "Você está sem internet" na hora, em vez de esperar o
  /// WebView falhar.
  Future<void> start() async {
    _networkSubscription = _connectivity.onNetworkChanged.listen(
      _onNetworkChanged,
    );
    if (!await _connectivity.hasNetwork()) {
      _showError(PortalErrorKind.noInternet);
    }
  }

  /// Reconexão automática: se o erro era "sem internet" e a rede voltou,
  /// tenta de novo sem o aluno precisar tocar em nada.
  void _onNetworkChanged(bool connected) {
    if (connected && _error == PortalErrorKind.noInternet) retry();
  }

  /// Tenta carregar de novo a página que falhou (botão "Tentar novamente").
  ///
  /// Retorna `false` se continua sem rede; a tela então avisa o aluno, em
  /// vez de fazer uma tentativa que já se sabe que vai falhar.
  Future<bool> retry() async {
    if (!await _connectivity.hasNetwork()) {
      _showError(PortalErrorKind.noInternet);
      return false;
    }
    // A tela de erro continua visível durante a nova tentativa (a barra de
    // progresso aparece por cima). Ela só some quando a página carregar
    // COM SUCESSO, evitando o "pisca-pisca" de erro → página → erro.
    final url = _lastRequestedUrl ?? Uri.parse(AppConfig.portalHomeUrl);
    await _webViewController?.loadUrl(
      urlRequest: URLRequest(url: WebUri.uri(url)),
    );
    return true;
  }

  // ---------------------------------------------------------------------
  // Ciclo de carregamento (RF04) e erros (RF03)
  // ---------------------------------------------------------------------

  /// Chamado quando o WebView nativo termina de ser criado.
  void attachWebView(InAppWebViewController controller) {
    _webViewController = controller;
  }

  /// Uma nova página começou a carregar.
  ///
  /// Atenção: no Android, este evento só chega quando o servidor COMEÇA A
  /// RESPONDER. Se o servidor demora (internet ruim, portal sobrecarregado),
  /// ele atrasa ou nem chega; por isso o carregamento também é iniciado
  /// pelo primeiro sinal de progresso (ver [onProgressChanged]).
  void onLoadStarted(Uri? url) {
    _logNavigation('carregando', url);
    if (url != null) _lastRequestedUrl = url;
    // Se o carregamento já começou pelo progresso, não reinicia: o
    // cronômetro de lentidão deve contar desde o início REAL.
    if (!_loadTracked) _beginLoading();
    notifyListeners();
  }

  /// O WebView informa o progresso em porcentagem (0 a 100).
  ///
  /// É o PRIMEIRO sinal de que uma navegação começou: chega antes do
  /// [onLoadStarted] (o log da Etapa 2 mostrou "progress: 10" antes de
  /// "onLoadStart"). Um progresso abaixo de 100 com nada carregando
  /// significa que uma nova página começou a ser pedida.
  void onProgressChanged(int percent) {
    if (!_loadTracked && percent < 100) _beginLoading();

    final value = percent.clamp(0, 100) / 100;
    // Evita redesenhar a barra quando o valor não mudou.
    if (value == _progress) return;
    _progress = value;
    notifyListeners();
  }

  /// Marca o início de um carregamento: mostra a barra (RF04) e começa a
  /// contar o tempo para o aviso de lentidão.
  ///
  /// Não apaga um erro já exibido: durante uma nova tentativa, a tela de
  /// erro continua visível até a página carregar com sucesso.
  void _beginLoading() {
    _isLoading = true;
    _progress = 0;
    _errorInCurrentLoad = false;
    _restartSlowLoadTimer();
    _loadTracked = true;
  }

  /// A página terminou de carregar.
  ///
  /// No Android, este evento acontece mesmo quando a página FALHOU (o
  /// WebView "termina de carregar" a página de erro dele). Por isso a tela
  /// de erro só é removida se nenhum erro ocorreu neste carregamento.
  void onLoadFinished(Uri? url) {
    _isLoading = false;
    _progress = 1;
    _cancelSlowLoadTimer();
    if (!_errorInCurrentLoad) _error = null;
    notifyListeners();
  }

  /// O WebView informou um erro de rede/conexão (RF03).
  ///
  /// Erros de sub-recursos (imagens, scripts, trechos de vídeo do Vimeo)
  /// são IGNORADOS: o log das aulas mostrou que eles acontecem com
  /// frequência sem atrapalhar a página. Só a página principal conta.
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

  void _showError(PortalErrorKind kind) {
    if (kDebugMode) debugPrint('[Portal] erro exibido: ${kind.name}');
    _error = kind;
    _errorInCurrentLoad = true;
    _isLoading = false;
    _isSlow = false;
    _cancelSlowLoadTimer();
    notifyListeners();
  }

  /// O processo que desenha as páginas caiu (falta de memória, falha do
  /// navegador do sistema...).
  ///
  /// Sem este tratamento, o Android ENCERRA O APP INTEIRO quando isso
  /// acontece. Aqui, o WebView antigo (inutilizável) é descartado e um
  /// novo é criado na mesma página: a tela usa [webViewGeneration] como
  /// chave do widget, e uma chave nova obriga o Flutter a recriá-lo.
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

  void _restartSlowLoadTimer() {
    _cancelSlowLoadTimer();
    _slowLoadTimer = Timer(slowLoadThreshold, () {
      if (!_isLoading || _error != null) return;
      _isSlow = true;
      notifyListeners();
    });
  }

  void _cancelSlowLoadTimer() {
    _loadTracked = false;
    _slowLoadTimer?.cancel();
    _slowLoadTimer = null;
    _isSlow = false;
  }

  // ---------------------------------------------------------------------
  // Navegação: menu (RF06), botão voltar (RF01), links externos (RF08)
  // ---------------------------------------------------------------------

  /// O endereço exibido mudou (RF06).
  ///
  /// Vem do evento `onUpdateVisitedHistory`, que também dispara quando o
  /// site troca de página SEM recarregar (sites de página única). Por isso
  /// é mais confiável que o `onLoadStart` para marcar a aba ativa.
  void onUrlChanged(Uri? url) {
    if (url == null || url == _currentUrl) return;
    _currentUrl = url;

    final index = destinationIndexFor(
      url,
      primary: MenuConfig.primary,
      more: MenuConfig.more,
    );
    // Página fora dos atalhos: mantém a aba anterior, pois o aluno chegou
    // aqui a partir dela.
    if (index != null) _selectedIndex = index;

    notifyListeners();
  }

  /// Abre um atalho do menu nativo (RF06).
  ///
  /// Passa pela mesma política de links do RF08: se algum dia um atalho
  /// apontar para fora dos domínios permitidos, ele abre fora do app.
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

  /// Recarrega a página atual (usado na ajuda de login).
  Future<void> reload() async => _webViewController?.reload();

  /// Tenta tratar o botão "voltar" dentro do WebView (RF01).
  ///
  /// Retorna `true` se voltou uma página no portal (o evento foi
  /// "consumido") ou `false` se não há histórico, e aí a tela deve
  /// perguntar se o usuário quer sair.
  ///
  /// O histórico é consultado NO MOMENTO do toque (`canGoBack()`), em vez
  /// de guardado numa variável: assim nunca fica desatualizado, mesmo
  /// quando o portal navega sozinho (redirecionamentos, scripts).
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

  /// Decide o que fazer quando o portal tenta abrir um endereço (RF08).
  ///
  /// - Só a página PRINCIPAL é avaliada. Conteúdos incorporados (iframes,
  ///   como o player do Vimeo nas aulas) vêm de outros domínios e precisam
  ///   continuar carregando dentro da página.
  /// - Endereços do portal carregam no WebView.
  /// - Os demais (ex.: reunião do Zoom) são entregues ao Android, e a
  ///   navegação no WebView é cancelada: o aluno continua na mesma página
  ///   do portal ao voltar do Zoom.
  Future<NavigationOutcome> onNavigationRequested(
    Uri? url, {
    required bool isMainFrame,
  }) async {
    if (url == null || !isMainFrame) return NavigationOutcome.loadInApp;
    if (decideLinkTarget(url) == LinkTarget.inApp) {
      // Guarda o endereço já no pedido: se o servidor não responder, o
      // "Tentar novamente" sabe qual página repetir, mesmo sem onLoadStart.
      _lastRequestedUrl = url;
      return NavigationOutcome.loadInApp;
    }

    _logNavigation('abrindo fora do app', url);
    final opened = await _linkLauncher.openOutsideApp(url);

    // Se o link externo veio de um redirecionamento no meio de um
    // carregamento, o WebView não avisará o fim desse carregamento; sem
    // isto, a barra de progresso ficaria presa na tela.
    if (_isLoading) onLoadFinished(url);

    return opened
        ? NavigationOutcome.openedOutsideApp
        : NavigationOutcome.failedToOpen;
  }

  /// Registra no console (apenas em modo debug) os endereços visitados.
  /// Serve para descobrir domínios que precisam entrar na lista de
  /// permitidos (ex.: uma página de login hospedada em outro domínio).
  ///
  /// Registra só esquema + domínio + caminho, SEM a query string (?a=b),
  /// porque ela pode conter tokens de sessão ou senhas de reunião do Zoom
  /// (RNF01 – LGPD). Em release, não registra nada.
  void _logNavigation(String action, Uri? url) {
    if (!kDebugMode || url == null) return;
    debugPrint('[Portal] $action ${url.scheme}://${url.host}${url.path}');
  }

  @override
  void dispose() {
    // O WebView nativo é destruído junto com o widget; aqui só soltamos a
    // referência e paramos de ouvir a rede e o cronômetro de lentidão.
    _webViewController = null;
    _networkSubscription?.cancel();
    _slowLoadTimer?.cancel();
    super.dispose();
  }
}
