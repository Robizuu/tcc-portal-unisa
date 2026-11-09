import 'package:flutter/material.dart';

import '../navigation/portal_shortcut.dart';

/// Atalhos do menu nativo (RF06).
///
/// Como o [AppConfig], concentra dados que dependem da instituição: se uma
/// URL do portal mudar, só este arquivo é alterado (RNF05).
///
/// A escolha dos atalhos veio das áreas mais acessadas pelos alunos. As
/// URLs foram coletadas no log de navegação do próprio app.
abstract final class MenuConfig {
  /// Abas fixas da barra de navegação. O Material Design 3 recomenda de 3 a
  /// 5 destinos; são 4 + a aba "Mais".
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
      url: 'https://digital.unisa.br/',
      patterns: [
        // O Moodle inteiro (disciplinas, aulas, vídeos)...
        UrlPattern('digital.unisa.br'),
        // ...e a lista de disciplinas do portal, que leva até ele.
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

  /// Itens secundários, exibidos ao tocar em "Mais".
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
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz,
      url: 'https://avalia.grupoa.com.br/Aluno',
      patterns: [UrlPattern('avalia.grupoa.com.br')],
    ),
  ];

  /// Domínio institucional, usado para reconhecer as telas de login.
  static const String institutionDomain = 'unisa.br';
}
