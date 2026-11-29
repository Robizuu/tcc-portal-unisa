/// Regra do botão "voltar" do Android (RF01).
///
/// - Há página anterior no WebView: volta uma página.
/// - Não há (tela inicial): pergunta se o usuário quer sair.
library;

/// Ação do botão voltar.
enum BackAction {
  /// Voltar uma página no histórico do WebView.
  goBackInWebView,

  /// Exibir o diálogo "Sair do aplicativo?".
  confirmExit,
}

/// Decide a ação do botão voltar conforme o histórico do WebView.
BackAction decideBackAction({required bool webViewCanGoBack}) {
  return webViewCanGoBack ? BackAction.goBackInWebView : BackAction.confirmExit;
}
