/// Modelo dos atalhos do menu e regras de navegação do menu (RF06).
library;

import 'package:flutter/widgets.dart';

import 'link_policy.dart';

/// Padrão de endereço: domínio (com subdomínios) + início do caminho.
///
/// Ex.: `UrlPattern('portalaluno.unisa.br', '/financeiro')` reconhece
/// `/financeiro/pagamentos`, `/financeiro/boletos` etc.
class UrlPattern {
  const UrlPattern(this.domain, [this.pathPrefix = '']);

  final String domain;

  /// Início do caminho; vazio aceita qualquer caminho do domínio.
  final String pathPrefix;

  bool matches(Uri uri) =>
      isHostInDomains(uri.host, [domain]) && uri.path.startsWith(pathPrefix);
}

/// Um atalho do menu.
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

  /// Ícone exibido quando o atalho está ativo.
  final IconData selectedIcon;

  /// Página aberta ao tocar no atalho.
  final String url;

  /// Páginas que pertencem a este atalho (usadas para marcar a aba ativa).
  final List<UrlPattern> patterns;

  Uri get uri => Uri.parse(url);

  bool matches(Uri page) => patterns.any((p) => p.matches(page));
}

/// Índice da aba a marcar para a página [url].
///
/// - Página de um atalho principal: o índice dele.
/// - Página de um item do "Mais": o índice da aba "Mais" (a última).
/// - Outra página: `null` (a aba anterior continua marcada).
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
bool isLoginPage(Uri? url, {required String institutionDomain}) {
  if (url == null) return false;
  return isHostInDomains(url.host, [institutionDomain]) &&
      url.path.startsWith('/login');
}

/// Largura a partir da qual o menu passa a ser uma barra lateral.
const double navigationRailBreakpoint = 600;

/// Diz se o menu deve ser lateral (celular deitado, tablet).
bool useNavigationRail(Size screenSize) =>
    screenSize.width >= navigationRailBreakpoint;
