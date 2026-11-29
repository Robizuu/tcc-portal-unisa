/// Classificação dos erros de carregamento do portal (RF03).
///
/// - Sem rede ligada: "sem internet".
/// - Certificado/SSL inválido: "conexão não segura".
/// - DNS, tempo esgotado, conexão recusada: "falha de conexão".
/// - Resposta inválida do servidor ou HTTP 5xx: "erro do servidor".
/// - HTTP 4xx e navegação cancelada: nenhuma tela de erro.
library;

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Tipos de erro exibidos ao aluno, com ícone, título e mensagem.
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

/// Erros que já indicam, por si só, ausência de internet.
final Set<WebResourceErrorType> _offlineErrors = {
  WebResourceErrorType.NOT_CONNECTED_TO_INTERNET,
  WebResourceErrorType.NETWORK_CONNECTION_LOST,
  WebResourceErrorType.INTERNATIONAL_ROAMING_OFF,
  WebResourceErrorType.DATA_NOT_ALLOWED,
};

/// Classifica um erro de rede da página principal.
///
/// [hasNetwork]: se o celular tem alguma rede ligada. Retorna `null` quando
/// o erro não deve gerar tela de erro.
PortalErrorKind? classifyWebError(
  WebResourceErrorType type, {
  required bool hasNetwork,
}) {
  // Navegação cancelada (ex.: outro link tocado antes do fim do carregamento).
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

/// Classifica uma resposta HTTP de erro da página principal.
///
/// Só os códigos 5xx geram tela de erro; nos 4xx (ex.: 404), o portal exibe
/// a própria página.
PortalErrorKind? classifyHttpError(int? statusCode) {
  if (statusCode == null || statusCode < 500) return null;
  return PortalErrorKind.serverError;
}
