import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/features/error/error_kind.dart';

/// Testes de unidade da tabela de classificação de erros (RF03).
void main() {
  group('classifyWebError', () {
    PortalErrorKind? comRede(WebResourceErrorType t) =>
        classifyWebError(t, hasNetwork: true);
    PortalErrorKind? semRede(WebResourceErrorType t) =>
        classifyWebError(t, hasNetwork: false);

    test('sem rede ligada, qualquer erro é "sem internet"', () {
      expect(
        semRede(WebResourceErrorType.HOST_LOOKUP),
        PortalErrorKind.noInternet,
      );
      expect(semRede(WebResourceErrorType.TIMEOUT), PortalErrorKind.noInternet);
    });

    test('erros que já indicam ausência de internet', () {
      expect(
        comRede(WebResourceErrorType.NOT_CONNECTED_TO_INTERNET),
        PortalErrorKind.noInternet,
      );
      expect(
        comRede(WebResourceErrorType.NETWORK_CONNECTION_LOST),
        PortalErrorKind.noInternet,
      );
    });

    test('com rede ligada, DNS/tempo esgotado/recusa = falha de conexão', () {
      // Ex.: Wi-Fi ligado, mas sem acesso real à internet.
      for (final tipo in [
        WebResourceErrorType.HOST_LOOKUP,
        WebResourceErrorType.TIMEOUT,
        WebResourceErrorType.CANNOT_CONNECT_TO_HOST,
        WebResourceErrorType.UNKNOWN,
      ]) {
        expect(
          comRede(tipo),
          PortalErrorKind.connectionFailed,
          reason: '$tipo',
        );
      }
    });

    test('certificado inválido = conexão não segura', () {
      expect(
        comRede(WebResourceErrorType.FAILED_SSL_HANDSHAKE),
        PortalErrorKind.insecureConnection,
      );
      expect(
        comRede(WebResourceErrorType.SERVER_CERTIFICATE_HAS_BAD_DATE),
        PortalErrorKind.insecureConnection,
      );
    });

    test('resposta inválida do servidor = erro do servidor', () {
      expect(
        comRede(WebResourceErrorType.BAD_SERVER_RESPONSE),
        PortalErrorKind.serverError,
      );
    });

    test('navegação cancelada não é erro', () {
      expect(comRede(WebResourceErrorType.CANCELLED), isNull);
      expect(semRede(WebResourceErrorType.CANCELLED), isNull);
    });
  });

  group('classifyHttpError', () {
    test('5xx = erro do servidor da instituição', () {
      for (final codigo in [500, 502, 503, 504]) {
        expect(
          classifyHttpError(codigo),
          PortalErrorKind.serverError,
          reason: '$codigo',
        );
      }
    });

    test('4xx fica com a página do próprio portal', () {
      expect(classifyHttpError(404), isNull);
      expect(classifyHttpError(403), isNull);
    });

    test('sem código, não é erro', () {
      expect(classifyHttpError(null), isNull);
    });
  });

  test('todo tipo de erro tem título e mensagem para o aluno', () {
    for (final kind in PortalErrorKind.values) {
      expect(kind.title, isNotEmpty, reason: kind.name);
      expect(kind.message, isNotEmpty, reason: kind.name);
    }
  });
}
