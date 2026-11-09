/// Classificação dos erros de carregamento do portal (RF03).
///
/// Funções puras: testadas em test/error_kind_test.dart e documentáveis no
/// TCC como tabela de decisão:
///
/// | Celular tem rede? | Erro informado pelo WebView        | Tipo exibido        |
/// |-------------------|------------------------------------|---------------------|
/// | não               | qualquer erro de rede              | sem internet        |
/// | sim               | certificado/SSL inválido           | conexão não segura  |
/// | sim               | DNS, tempo esgotado, recusa etc.   | falha de conexão    |
/// | sim               | resposta inválida do servidor      | erro do servidor    |
/// | —                 | HTTP 5xx                           | erro do servidor    |
/// | —                 | HTTP 4xx (ex.: 404)                | nenhum (o portal mostra a página dele) |
/// | —                 | navegação cancelada                | nenhum              |
library;

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Tipos de erro exibidos ao aluno, com os textos da tela de erro.
///
/// Os textos seguem a heurística nº 9 de Nielsen: dizem O QUE aconteceu,
/// de QUEM é o problema e O QUE fazer, sem jargão técnico.
enum PortalErrorKind {
  noInternet(
    icon: Icons.wifi_off,
    title: 'Você está sem internet',
    message:
        'Verifique o Wi-Fi ou os dados móveis. O portal será recarregado '
        'automaticamente quando a conexão voltar.',
  ),
  connectionFailed(
    icon: Icons.cloud_off,
    title: 'Não foi possível conectar ao portal',
    message:
        'A conexão pode estar instável ou sem acesso à internet, ou o '
        'portal pode estar temporariamente fora do ar.',
  ),
  serverError(
    icon: Icons.domain_disabled,
    title: 'O portal da UNISA está com problemas',
    message:
        'O erro aconteceu no servidor da instituição, não no seu celular. '
        'Tente novamente em alguns minutos.',
  ),
  insecureConnection(
    icon: Icons.gpp_bad_outlined,
    title: 'Conexão não segura',
    message:
        'Não foi possível confirmar a segurança da conexão com o portal e, '
        'para proteger seus dados, a página não foi aberta. Verifique se a '
        'data e a hora do celular estão corretas.',
  );

  const PortalErrorKind({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;
}

/// Erros de certificado/criptografia (SSL/TLS).
final Set<WebResourceErrorType> _securityErrors = {
  WebResourceErrorType.FAILED_SSL_HANDSHAKE,
  WebResourceErrorType.SECURE_CONNECTION_FAILED,
  WebResourceErrorType.TLS_CERTIFICATE_GENERIC_ERROR,
  WebResourceErrorType.SERVER_CERTIFICATE_BAD_IDENTITY,
  WebResourceErrorType.SERVER_CERTIFICATE_HAS_BAD_DATE,
  WebResourceErrorType.SERVER_CERTIFICATE_HAS_UNKNOWN_ROOT,
  WebResourceErrorType.SERVER_CERTIFICATE_NOT_YET_VALID,
  WebResourceErrorType.SERVER_CERTIFICATE_REVOKED,
  WebResourceErrorType.SERVER_CERTIFICATE_UNTRUSTED,
  WebResourceErrorType.CLIENT_CERTIFICATE_REJECTED,
  WebResourceErrorType.CLIENT_CERTIFICATE_REQUIRED,
};

/// Erros que, por si só, já indicam ausência de internet.
final Set<WebResourceErrorType> _offlineErrors = {
  WebResourceErrorType.NOT_CONNECTED_TO_INTERNET,
  WebResourceErrorType.NETWORK_CONNECTION_LOST,
  WebResourceErrorType.INTERNATIONAL_ROAMING_OFF,
  WebResourceErrorType.DATA_NOT_ALLOWED,
};

/// Classifica um erro do WebView na PÁGINA PRINCIPAL.
///
/// [hasNetwork] vem do connectivity_plus: diz se o Wi-Fi ou os dados móveis
/// estão ligados. Não garante que haja internet (um Wi-Fi sem internet
/// conta como "ligado"), por isso o tipo do erro também é considerado.
///
/// Retorna `null` quando o erro não deve gerar tela de erro.
PortalErrorKind? classifyWebError(
  WebResourceErrorType type, {
  required bool hasNetwork,
}) {
  // Navegação cancelada (ex.: o aluno tocou em outro link antes de a
  // página terminar de carregar). Não é um erro do ponto de vista dele.
  if (type == WebResourceErrorType.CANCELLED) return null;

  if (!hasNetwork || _offlineErrors.contains(type)) {
    return PortalErrorKind.noInternet;
  }
  if (_securityErrors.contains(type)) return PortalErrorKind.insecureConnection;
  if (type == WebResourceErrorType.BAD_SERVER_RESPONSE) {
    return PortalErrorKind.serverError;
  }
  return PortalErrorKind.connectionFailed;
}

/// Classifica uma resposta HTTP de erro na PÁGINA PRINCIPAL.
///
/// Só os erros 5xx (500, 502, 503, 504…) viram tela de erro: indicam falha
/// no servidor. Os 4xx (ex.: 404, página não encontrada) são respondidos
/// com uma página do próprio portal, que tem menu e links úteis; trocá-la
/// pela nossa tela esconderia essa informação.
PortalErrorKind? classifyHttpError(int? statusCode) {
  if (statusCode == null || statusCode < 500) return null;
  return PortalErrorKind.serverError;
}
