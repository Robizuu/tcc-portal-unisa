import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/features/portal/portal_controller.dart';

/// Testes de unidade do PortalController (lógica do RF04).
/// Não precisam de WebView: simulamos os eventos que ele enviaria.
void main() {
  late PortalController controller;

  setUp(() => controller = PortalController());
  tearDown(() => controller.dispose());

  test('começa em estado de carregamento, com progresso zero', () {
    expect(controller.isLoading, isTrue);
    expect(controller.progress, 0);
  });

  test('converte a porcentagem do WebView (0–100) para 0.0–1.0', () {
    controller.onProgressChanged(45);
    expect(controller.progress, closeTo(0.45, 0.001));
  });

  test('ignora valores fora da faixa 0–100', () {
    controller.onProgressChanged(150);
    expect(controller.progress, 1);
    controller.onProgressChanged(-10);
    expect(controller.progress, 0);
  });

  test('não notifica os ouvintes quando o progresso não muda', () {
    var notificacoes = 0;
    controller.addListener(() => notificacoes++);

    controller.onProgressChanged(30);
    controller.onProgressChanged(30);

    expect(notificacoes, 1);
  });

  test('ciclo completo: início → progresso → fim', () {
    controller.onLoadStarted(Uri.parse('https://portalaluno.unisa.br/inicio'));
    expect(controller.isLoading, isTrue);
    expect(controller.progress, 0);

    controller.onProgressChanged(80);
    controller.onLoadFinished(Uri.parse('https://portalaluno.unisa.br/inicio'));

    expect(controller.isLoading, isFalse);
    expect(controller.progress, 1);
  });

  test('nova navegação reinicia o progresso', () {
    controller.onLoadFinished(null);
    controller.onLoadStarted(Uri.parse('https://digital.unisa.br/'));

    expect(controller.isLoading, isTrue);
    expect(controller.progress, 0);
  });
}
