/// Regras que decidem ONDE cada link é aberto (RF08).
///
/// São funções puras (sem WebView, sem Flutter): podem ser testadas com
/// testes de unidade (test/link_policy_test.dart) e documentadas no TCC
/// como uma tabela de decisão:
///
/// | Endereço                                   | Onde abre                 |
/// |--------------------------------------------|---------------------------|
/// | http(s) de domínio permitido               | dentro do app (WebView)   |
/// | http(s) de outro domínio                   | fora do app               |
/// | tel:, mailto:, zoomus: e outros esquemas   | fora do app               |
/// | about:, data:, blob:, javascript:          | dentro do app (internos)  |
///
/// "Fora do app" significa: o app nativo do serviço, quando houver um
/// (ex.: Zoom), ou o navegador padrão.
library;

import '../config/app_config.dart';

/// Onde um link deve ser aberto.
enum LinkTarget {
  /// Carregar no WebView do próprio app.
  inApp,

  /// Entregar ao Android (app nativo do serviço ou navegador).
  outsideApp,
}

/// Esquemas que o próprio navegador usa internamente (páginas em branco,
/// arquivos gerados por scripts, imagens embutidas). Não são "links
/// externos" e precisam continuar no WebView.
const Set<String> _internalSchemes = {'about', 'data', 'blob', 'javascript'};

/// Diz se [host] pertence a algum domínio da lista.
///
/// Vale o domínio exato e seus subdomínios: 'portalaluno.unisa.br' pertence
/// a 'unisa.br'. A comparação exige o ponto antes do domínio, para que
/// endereços parecidos NÃO passem (segurança):
/// - 'notunisa.br' termina com 'unisa.br', mas é outro domínio;
/// - 'unisa.br.golpe.com' contém 'unisa.br', mas pertence a 'golpe.com'.
bool isHostInDomains(String host, List<String> domains) {
  // Domínios não diferenciam maiúsculas; um ponto final ("unisa.br.") é
  // uma forma válida, porém rara, de escrever o mesmo domínio.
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

  // tel:, mailto:, zoomus:, intent:, market: etc. são feitos para outros
  // apps; o WebView não sabe abri-los (daria "ERR_UNKNOWN_URL_SCHEME").
  return LinkTarget.outsideApp;
}

/// Diz se [uri] deve tentar primeiro o app nativo do serviço (ex.: Zoom),
/// antes do navegador.
bool prefersNativeApp(
  Uri uri, {
  List<String> nativeAppDomains = AppConfig.nativeAppDomains,
}) {
  return isHostInDomains(uri.host, nativeAppDomains);
}
