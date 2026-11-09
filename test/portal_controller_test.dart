import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/features/portal/portal_controller.dart';
import 'package:portal_unisa/services/link_launcher_service.dart';

/// Versão falsa do serviço: não abre nada de verdade, só registra os
/// endereços e devolve o resultado configurado.
class FakeLinkLauncher implements LinkLauncherService {
  FakeLinkLauncher({this.succeeds = true});

  final bool succeeds;
  final List<Uri> opened = [];

  @override
  Future<bool> openOutsideApp(Uri uri) async {
    opened.add(uri);
    return succeeds;
  }
}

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

  group('links externos (RF08)', () {
    final zoom = Uri.parse('https://unisa.zoom.us/j/123456789?pwd=abc');

    test('página do portal carrega no app, sem abrir nada fora', () async {
      final launcher = FakeLinkLauncher();
      final c = PortalController(linkLauncher: launcher);

      final outcome = await c.onNavigationRequested(
        Uri.parse('https://digital.unisa.br/course/view.php?id=1'),
        isMainFrame: true,
      );

      expect(outcome, NavigationOutcome.loadInApp);
      expect(launcher.opened, isEmpty);
      c.dispose();
    });

    test('link do Zoom na página principal abre fora do app', () async {
      final launcher = FakeLinkLauncher();
      final c = PortalController(linkLauncher: launcher);

      final outcome = await c.onNavigationRequested(zoom, isMainFrame: true);

      expect(outcome, NavigationOutcome.openedOutsideApp);
      expect(launcher.opened, [zoom]);
      c.dispose();
    });

    test(
      'conteúdo incorporado (iframe) de outro domínio continua na página',
      () async {
        final launcher = FakeLinkLauncher();
        final c = PortalController(linkLauncher: launcher);

        final outcome = await c.onNavigationRequested(
          Uri.parse('https://player.vimeo.com/video/123'),
          isMainFrame: false,
        );

        expect(outcome, NavigationOutcome.loadInApp);
        expect(launcher.opened, isEmpty);
        c.dispose();
      },
    );

    test('informa falha quando nenhum app consegue abrir o link', () async {
      final c = PortalController(
        linkLauncher: FakeLinkLauncher(succeeds: false),
      );

      final outcome = await c.onNavigationRequested(zoom, isMainFrame: true);

      expect(outcome, NavigationOutcome.failedToOpen);
      c.dispose();
    });

    test('não deixa a barra de progresso presa ao sair do app', () async {
      final c = PortalController(linkLauncher: FakeLinkLauncher());
      expect(c.isLoading, isTrue);

      await c.onNavigationRequested(zoom, isMainFrame: true);

      expect(c.isLoading, isFalse);
      c.dispose();
    });
  });

  group('menu nativo (RF06)', () {
    test('começa na aba "Início", fora da tela de login', () {
      expect(controller.selectedIndex, 0);
      expect(controller.isOnLoginPage, isFalse);
    });

    test('a aba ativa acompanha a página exibida', () {
      controller.onUrlChanged(
        Uri.parse('https://portalaluno.unisa.br/financeiro/pagamentos'),
      );
      expect(controller.selectedIndex, 3);

      controller.onUrlChanged(Uri.parse('https://digital.unisa.br/'));
      expect(controller.selectedIndex, 1);
    });

    test('página sem atalho mantém a aba anterior', () {
      controller.onUrlChanged(
        Uri.parse('https://portalaluno.unisa.br/cursos-notas/notas-faltas'),
      );
      controller.onUrlChanged(
        Uri.parse('https://portalaluno.unisa.br/minha-area/perfil'),
      );

      expect(controller.selectedIndex, 2);
    });

    test('reconhece a tela de login e a saída dela', () {
      controller.onUrlChanged(
        Uri.parse('https://portalaluno.unisa.br/login/prelogin'),
      );
      expect(controller.isOnLoginPage, isTrue);

      controller.onUrlChanged(Uri.parse('https://portalaluno.unisa.br/inicio'));
      expect(controller.isOnLoginPage, isFalse);
    });

    test('não notifica quando o endereço não mudou', () {
      final url = Uri.parse('https://portalaluno.unisa.br/inicio');
      var notificacoes = 0;
      controller.addListener(() => notificacoes++);

      controller.onUrlChanged(url);
      controller.onUrlChanged(url);

      expect(notificacoes, 1);
    });
  });
}
