import 'package:flutter/material.dart';

import '../navigation/portal_shortcut.dart';

/// Atalhos do menu nativo (RF06).
abstract final class MenuConfig {
  /// Abas fixas da barra de navegação (a aba "Mais" é acrescentada no fim).
  static const List<PortalShortcut> primary = [
    PortalShortcut(
      label: 'Início',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      url: 'https://portalaluno.unisa.br/inicio',
      patterns: [UrlPattern('portalaluno.unisa.br', '/inicio')],
    ),
    PortalShortcut(
      label: 'Aulas',
      icon: Icons.school_outlined,
      selectedIcon: Icons.school,
      // Lista de disciplinas do portal, que faz o login único no Moodle.
      url: 'https://portalaluno.unisa.br/disciplinas-virtuais',
      patterns: [
        // Moodle (disciplinas, aulas e vídeos).
        UrlPattern('digital.unisa.br'),
        // Lista de disciplinas do portal.
        UrlPattern('portalaluno.unisa.br', '/disciplinas-virtuais'),
      ],
    ),
    PortalShortcut(
      label: 'Notas',
      icon: Icons.grading_outlined,
      selectedIcon: Icons.grading,
      url: 'https://portalaluno.unisa.br/cursos-notas/notas-faltas',
      patterns: [UrlPattern('portalaluno.unisa.br', '/cursos-notas')],
    ),
    PortalShortcut(
      label: 'Financeiro',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet,
      url: 'https://portalaluno.unisa.br/financeiro/pagamentos',
      patterns: [UrlPattern('portalaluno.unisa.br', '/financeiro')],
    ),
  ];

  /// Itens exibidos ao tocar em "Mais".
  static const List<PortalShortcut> more = [
    PortalShortcut(
      label: 'Requerimentos',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description,
      url: 'https://portalaluno.unisa.br/requerimentos/create',
      patterns: [UrlPattern('portalaluno.unisa.br', '/requerimentos')],
    ),
    PortalShortcut(
      label: 'Fale conosco',
      icon: Icons.chat_outlined,
      selectedIcon: Icons.chat,
      url: 'https://portalaluno.unisa.br/minha-area/fale-conosco',
      patterns: [
        UrlPattern('portalaluno.unisa.br', '/minha-area/fale-conosco'),
      ],
    ),
    PortalShortcut(
      label: 'Agendar atendimento com a coordenação',
      icon: Icons.event_outlined,
      selectedIcon: Icons.event,
      url: 'https://www.agendamentocoordenacaounisa.com/',
      patterns: [UrlPattern('agendamentocoordenacaounisa.com')],
    ),
    PortalShortcut(
      label: 'Avaliações',
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
      // Página de avaliações do portal, que faz o login único na plataforma.
      url: 'https://portalaluno.unisa.br/avaliacoes',
      patterns: [
        UrlPattern('portalaluno.unisa.br', '/avaliacoes'),
        UrlPattern('avalia.grupoa.com.br'),
      ],
    ),
  ];

  /// Domínio da instituição, usado para reconhecer as telas de login.
  static const String institutionDomain = 'unisa.br';
}
