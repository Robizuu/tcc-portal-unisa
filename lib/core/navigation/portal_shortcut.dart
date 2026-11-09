/// Modelo dos atalhos do menu nativo e regras puras de navegação (RF06).
///
/// Tudo aqui é testável sem WebView (test/portal_shortcut_test.dart).
library;

import 'package:flutter/widgets.dart';

import 'link_policy.dart';

/// Um "padrão" de endereço: domínio (com subdomínios) + início do caminho.
///
/// Ex.: `UrlPattern('portalaluno.unisa.br', '/financeiro')` reconhece
/// `/financeiro/pagamentos`, `/financeiro/boletos` etc.
class UrlPattern {
  const UrlPattern(this.domain, [this.pathPrefix = '']);

  final String domain;

  /// Vazio: qualquer caminho do domínio.
  final String pathPrefix;

  bool matches(Uri uri) =>
      isHostInDomains(uri.host, [domain]) && uri.path.startsWith(pathPrefix);
}

/// Um atalho do menu nativo.
class PortalShortcut {
  const PortalShortcut({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.url,
    required this.patterns,
  });

  final String label;
  final IconData icon;

  /// Ícone "preenchido" da aba ativa (padrão do Material Design 3).
  final IconData selectedIcon;

  /// Página aberta ao tocar no atalho. Fica como String (e não Uri) para
  /// que a lista de atalhos possa ser `const`.
  final String url;

  /// Páginas que "pertencem" a este atalho, usadas para marcar a aba ativa.
  final List<UrlPattern> patterns;

  Uri get uri => Uri.parse(url);

  bool matches(Uri page) => patterns.any((p) => p.matches(page));
}

/// Índice da aba que deve aparecer marcada para a página [url].
///
/// - Página de um atalho principal: o índice desse atalho.
/// - Página de um item do "Mais": o índice da aba "Mais" (a última).
/// - Qualquer outra (ou desconhecida): `null`; a tela mantém a aba anterior.
int? destinationIndexFor(
  Uri? url, {
  required List<PortalShortcut> primary,
  required List<PortalShortcut> more,
}) {
  if (url == null) return null;

  final index = primary.indexWhere((s) => s.matches(url));
  if (index != -1) return index;

  if (more.any((s) => s.matches(url))) return primary.length;
  return null;
}

/// Diz se [url] é uma tela de login da instituição (portal ou Moodle).
///
/// Nessas telas o menu de atalhos não faz sentido (tudo redirecionaria ao
/// login), e o app mostra a ajuda "Problemas para entrar?" no lugar.
bool isLoginPage(Uri? url, {required String institutionDomain}) {
  if (url == null) return false;
  return isHostInDomains(url.host, [institutionDomain]) &&
      url.path.startsWith('/login');
}

/// Largura a partir da qual o menu vira uma barra LATERAL.
///
/// 600dp é o limite da classe de janela "compacta" do Material Design 3:
/// abaixo disso (celular em pé) usa-se a barra inferior; acima (celular
/// deitado, tablet), a barra lateral, que não rouba altura do conteúdo.
const double navigationRailBreakpoint = 600;

bool useNavigationRail(Size screenSize) =>
    screenSize.width >= navigationRailBreakpoint;
