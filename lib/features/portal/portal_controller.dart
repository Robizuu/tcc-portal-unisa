import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'back_navigation.dart';

/// Estado da tela do portal (padrão ChangeNotifier).
///
/// Guarda SOMENTE informações de navegação e carregamento: progresso,
/// se está carregando, e a referência ao controlador nativo do WebView.
/// Nunca guarda conteúdo de páginas, formulários ou credenciais (RNF01).
///
/// Separar este estado da tela (widget) traz duas vantagens:
/// 1. a lógica pode ser testada sem um WebView real (ver test/);
/// 2. só os widgets que dependem de um dado específico são redesenhados
///    quando ele muda (ex.: a barra de progresso), e o WebView não.
class PortalController extends ChangeNotifier {
  InAppWebViewController? _webViewController;
  double _progress = 0;
  bool _isLoading = true;

  /// Progresso do carregamento, de 0.0 a 1.0.
  double get progress => _progress;

  /// Se há uma página carregando neste momento.
  bool get isLoading => _isLoading;

  /// Controlador nativo do WebView. Usado para voltar no histórico (RF01) e,
  /// nas próximas etapas, para recarregar e abrir os atalhos do menu.
  InAppWebViewController? get webViewController => _webViewController;

  /// Chamado quando o WebView nativo termina de ser criado.
  void attachWebView(InAppWebViewController controller) {
    _webViewController = controller;
  }

  /// Uma nova página começou a carregar.
  void onLoadStarted(Uri? url) {
    _logNavigation(url);
    _isLoading = true;
    _progress = 0;
    notifyListeners();
  }

  /// O WebView informa o progresso em porcentagem (0 a 100).
  void onProgressChanged(int percent) {
    final value = percent.clamp(0, 100) / 100;
    // Evita redesenhar a barra quando o valor não mudou.
    if (value == _progress) return;
    _progress = value;
    notifyListeners();
  }

  /// A página terminou de carregar.
  void onLoadFinished(Uri? url) {
    _isLoading = false;
    _progress = 1;
    notifyListeners();
  }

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

  /// Registra no console (apenas em modo debug) quais endereços o portal
  /// visita. Serve para descobrir domínios que precisam entrar na lista de
  /// permitidos (ex.: uma página de login hospedada em outro domínio).
  ///
  /// Registra só domínio + caminho, SEM a query string (?a=b), porque ela
  /// pode conter tokens de sessão (RNF01 – LGPD). Em release, não registra nada.
  void _logNavigation(Uri? url) {
    if (!kDebugMode || url == null) return;
    debugPrint('[Portal] carregando ${url.host}${url.path}');
  }

  @override
  void dispose() {
    // O WebView nativo é destruído junto com o widget; aqui só soltamos a
    // referência para não segurar memória.
    _webViewController = null;
    super.dispose();
  }
}
