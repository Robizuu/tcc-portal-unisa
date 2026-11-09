import 'dart:async';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/features/error/error_kind.dart';
import 'package:portal_unisa/features/portal/portal_controller.dart';
import 'package:portal_unisa/services/connectivity_service.dart';

/// Rede "falsa": o teste decide se há conexão e quando ela muda.
class FakeConnectivity implements ConnectivityService {
  FakeConnectivity({this.connected = true});

  bool connected;
  final _changes = StreamController<bool>.broadcast();

  void change(bool value) {
    connected = value;
    _changes.add(value);
  }

  @override
  Future<bool> hasNetwork() async => connected;

  @override
  Stream<bool> get onNetworkChanged => _changes.stream;
}

/// Controller que conta as novas tentativas (sem WebView de verdade).
class CountingController extends PortalController {
  CountingController(FakeConnectivity rede) : super(connectivity: rede);

  int retries = 0;

  @override
  Future<bool> retry() {
    retries++;
    return super.retry();
  }
}

/// Testes do tratamento de erros, conectividade, lentidão e queda (RF03, RF09).
void main() {
  final portal = Uri.parse('https://portalaluno.unisa.br/inicio');

  group('erros de carregamento', () {
    test('erro na página principal exibe a tela de erro', () async {
      final c = PortalController(connectivity: FakeConnectivity());
      c.onLoadStarted(portal);

      await c.onWebError(isMainFrame: true, type: WebResourceErrorType.TIMEOUT);

      expect(c.error, PortalErrorKind.connectionFailed);
      expect(c.isLoading, isFalse);
      c.dispose();
    });

    test('erro em trecho de vídeo (iframe/sub-recurso) é ignorado', () async {
      // Caso real do log: falhas em segmentos do Vimeo durante a aula.
      final c = PortalController(connectivity: FakeConnectivity());

      await c.onWebError(
        isMainFrame: false,
        type: WebResourceErrorType.UNKNOWN,
      );

      expect(c.error, isNull);
      c.dispose();
    });

    test('sem rede, o erro é "sem internet"', () async {
      final c = PortalController(
        connectivity: FakeConnectivity(connected: false),
      );

      await c.onWebError(
        isMainFrame: true,
        type: WebResourceErrorType.HOST_LOOKUP,
      );

      expect(c.error, PortalErrorKind.noInternet);
      c.dispose();
    });

    test('HTTP 503 na página principal = erro do servidor', () {
      final c = PortalController(connectivity: FakeConnectivity());

      c.onHttpError(isMainFrame: true, statusCode: 503);

      expect(c.error, PortalErrorKind.serverError);
      c.dispose();
    });

    test('a tela de erro continua durante a nova tentativa', () async {
      final c = PortalController(connectivity: FakeConnectivity());
      c.onLoadStarted(portal);
      await c.onWebError(isMainFrame: true, type: WebResourceErrorType.TIMEOUT);
      // No Android, o "fim do carregamento" vem mesmo após o erro.
      c.onLoadFinished(portal);
      expect(c.error, isNotNull);

      // Nova tentativa começa: a tela de erro NÃO pisca/some ainda.
      c.onLoadStarted(portal);
      expect(c.error, isNotNull);

      // Só some quando a página carrega com sucesso.
      c.onLoadFinished(portal);
      expect(c.error, isNull);
      c.dispose();
    });
  });

  group('conectividade (RF09 e reconexão)', () {
    test('ao abrir sem rede, mostra "sem internet" na hora', () async {
      final c = PortalController(
        connectivity: FakeConnectivity(connected: false),
      );

      await c.start();

      expect(c.error, PortalErrorKind.noInternet);
      c.dispose();
    });

    test('ao abrir com rede, não mostra erro', () async {
      final c = PortalController(connectivity: FakeConnectivity());

      await c.start();

      expect(c.error, isNull);
      c.dispose();
    });

    test('quando a rede volta, tenta de novo sozinho', () async {
      final rede = FakeConnectivity(connected: false);
      final c = CountingController(rede);
      await c.start();
      expect(c.error, PortalErrorKind.noInternet);

      rede.change(true);
      await Future<void>.delayed(Duration.zero);

      expect(c.retries, 1);
      c.dispose();
    });

    test('"Tentar novamente" ainda sem rede avisa que falhou', () async {
      final c = PortalController(
        connectivity: FakeConnectivity(connected: false),
      );

      expect(await c.retry(), isFalse);
      expect(c.error, PortalErrorKind.noInternet);
      c.dispose();
    });
  });

  group('queda do WebView', () {
    test('recria o WebView na última página vista', () {
      final c = PortalController(connectivity: FakeConnectivity());
      final aula = Uri.parse('https://digital.unisa.br/mod/page/view.php?id=1');
      c.onUrlChanged(aula);
      final geracaoAntes = c.webViewGeneration;

      c.onRenderProcessGone();

      expect(c.webViewGeneration, geracaoAntes + 1);
      expect(c.restoreUrl, aula);
      c.dispose();
    });
  });

  group('aviso de lentidão', () {
    // testWidgets controla o relógio: dá para "avançar" 15 s na hora.
    testWidgets('aparece após o limite, se ainda estiver carregando', (
      tester,
    ) async {
      final c = PortalController(connectivity: FakeConnectivity());
      c.onLoadStarted(portal);

      await tester.pump(const Duration(seconds: 14));
      expect(c.isSlow, isFalse);

      await tester.pump(const Duration(seconds: 2));
      expect(c.isSlow, isTrue);

      c.onLoadFinished(portal);
      expect(c.isSlow, isFalse);
      c.dispose();
    });

    // Regressão (achado no teste manual com a porta 81): se o servidor não
    // responde, o Android manda só o progresso e NUNCA o onLoadStart. Antes
    // da correção, a barra não aparecia e o aviso de lentidão não disparava.
    testWidgets('servidor que não responde: só o progresso já basta', (
      tester,
    ) async {
      final c = PortalController(connectivity: FakeConnectivity());
      c.onLoadFinished(portal); // página anterior carregada

      c.onProgressChanged(10); // novo pedido, sem resposta do servidor
      expect(c.isLoading, isTrue); // a barra de progresso aparece

      await tester.pump(const Duration(seconds: 16));
      expect(c.isSlow, isTrue); // e o aviso de lentidão também

      c.dispose();
    });

    testWidgets('onLoadStart tardio não reinicia o cronômetro', (tester) async {
      final c = PortalController(connectivity: FakeConnectivity());
      c.onLoadFinished(portal);

      c.onProgressChanged(10);
      await tester.pump(const Duration(seconds: 10));
      c.onLoadStarted(portal); // servidor finalmente respondeu
      await tester.pump(const Duration(seconds: 6));

      // 16 s desde o pedido real: o aviso já deve estar visível.
      expect(c.isSlow, isTrue);
      c.dispose();
    });

    test('progresso 100 repetido após o fim não reabre o carregamento', () {
      final c = PortalController(connectivity: FakeConnectivity());
      c.onLoadFinished(portal);

      c.onProgressChanged(100);

      expect(c.isLoading, isFalse);
      c.dispose();
    });

    test(
      '"Tentar novamente" repete a página pedida, mesmo sem resposta',
      () async {
        final c = PortalController(connectivity: FakeConnectivity());
        final notas = Uri.parse(
          'https://portalaluno.unisa.br/cursos-notas/notas-faltas',
        );

        await c.onNavigationRequested(notas, isMainFrame: true);

        expect(c.restoreUrl, notas);
        c.dispose();
      },
    );

    testWidgets('não aparece se a página carrega a tempo', (tester) async {
      final c = PortalController(connectivity: FakeConnectivity());
      c.onLoadStarted(portal);
      c.onLoadFinished(portal);

      await tester.pump(const Duration(seconds: 20));

      expect(c.isSlow, isFalse);
      c.dispose();
    });
  });
}
