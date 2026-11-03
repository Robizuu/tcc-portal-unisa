import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/features/portal/back_navigation.dart';

/// Testes de unidade da tabela de decisão do botão voltar (RF01).
void main() {
  test('com histórico no WebView, volta uma página', () {
    expect(
      decideBackAction(webViewCanGoBack: true),
      BackAction.goBackInWebView,
    );
  });

  test('sem histórico (tela inicial), pede confirmação para sair', () {
    expect(
      decideBackAction(webViewCanGoBack: false),
      BackAction.confirmExit,
    );
  });
}
