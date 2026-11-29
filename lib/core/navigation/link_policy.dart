/// Regras que decidem onde cada link é aberto (RF08).
///
/// - http(s) de domínio permitido: dentro do app.
/// - http(s) de outro domínio: fora do app.
/// - tel:, mailto:, zoomus: e outros esquemas: fora do app.
/// - about:, data:, blob:, javascript: (internos do navegador): dentro do app.
library;

import '../config/app_config.dart';

/// Onde um link deve ser aberto.
enum LinkTarget {
  /// No WebView do app.
  inApp,

  /// Fora do app (app do serviço ou navegador).
  outsideApp,
}

/// Esquemas usados internamente pelo navegador.
const Set<String> _internalSchemes = {'about', 'data', 'blob', 'javascript'};

/// Diz se [host] pertence a algum domínio da lista (o próprio domínio ou um
/// subdomínio).
///
/// Exige o ponto antes do domínio: 'notunisa.br' e 'unisa.br.golpe.com' não
/// pertencem a 'unisa.br'.
bool isHostInDomains(String host, List<String> domains) {
  // Ignora maiúsculas e um eventual ponto final ("unisa.br.").
  final normalized = host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  if (normalized.isEmpty) return false;

  return domains.any(
    (domain) => normalized == domain || normalized.endsWith('.$domain'),
  );
}

/// Decide se [uri] abre dentro ou fora do app.
LinkTarget decideLinkTarget(
  Uri uri, {
  List<String> allowedDomains = AppConfig.allowedDomains,
}) {
  final scheme = uri.scheme.toLowerCase();

  if (_internalSchemes.contains(scheme)) return LinkTarget.inApp;

  if (scheme == 'http' || scheme == 'https') {
    return isHostInDomains(uri.host, allowedDomains)
        ? LinkTarget.inApp
        : LinkTarget.outsideApp;
  }

  // Esquemas de outros apps (tel:, mailto:, zoomus:...).
  return LinkTarget.outsideApp;
}

/// Diz se [uri] deve abrir primeiro no app do serviço (ex.: Zoom) em vez do
/// navegador.
bool prefersNativeApp(
  Uri uri, {
  List<String> nativeAppDomains = AppConfig.nativeAppDomains,
}) {
  return isHostInDomains(uri.host, nativeAppDomains);
}
