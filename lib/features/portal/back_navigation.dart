/// Regra de decisão do botão "voltar" do Android (RF01 / BUG-01).
///
/// Fica isolada numa função PURA (sem WebView, sem Flutter), por dois motivos:
/// 1. pode ser testada com testes de unidade simples (test/back_navigation_test.dart);
/// 2. vira uma "tabela de decisão" fácil de documentar no TCC.
///
/// | O WebView tem página anterior? | Ação                         |
/// |--------------------------------|------------------------------|
/// | sim                            | voltar uma página no portal  |
/// | não (tela inicial)             | perguntar se deseja sair     |
///
/// Na Etapa 7 esta regra ganhará mais uma linha: se um vídeo estiver em
/// tela cheia, o voltar deve apenas sair da tela cheia.
library;

/// O que fazer quando o usuário aperta "voltar".
enum BackAction {
  /// Voltar uma página no histórico do WebView.
  goBackInWebView,

  /// Não há para onde voltar: exibir o diálogo "Deseja sair do aplicativo?".
  confirmExit,
}

/// Decide a ação do botão voltar a partir do estado do WebView.
BackAction decideBackAction({required bool webViewCanGoBack}) {
  return webViewCanGoBack ? BackAction.goBackInWebView : BackAction.confirmExit;
}
