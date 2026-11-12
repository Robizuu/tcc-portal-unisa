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
      // Decisão de projeto (opção A): o atalho abre a lista de disciplinas
      // do PORTAL, e não o Moodle direto. O portal faz o login único (SSO)
      // no Moodle; indo direto a digital.unisa.br logo após o login, o
      // Moodle ainda não tinha sessão e pedia login de novo.
      // Alternativas descartadas: copiar o link de SSO do portal (scraping,
      // contraria RNF01/RNF02) e redirecionar ao detectar o login do Moodle
      // (opção C: funciona, mas a tela "pisca" e troca sozinha).
      url: 'https://portalaluno.unisa.br/disciplinas-virtuais',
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
      // fact_check (lista com marcações): o ícone "quiz" (quadrado com "?")
      // parecia um ícone quebrado nos testes.
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
      // Decisão de projeto (opção A), pelo mesmo motivo do atalho "Aulas": a
      // página do portal faz o login único na plataforma de avaliações
      // (avalia.grupoa.com.br).
      url: 'https://portalaluno.unisa.br/avaliacoes',
      patterns: [
        UrlPattern('portalaluno.unisa.br', '/avaliacoes'),
        UrlPattern('avalia.grupoa.com.br'),
      ],
    ),
  ];

  /// Domínio institucional, usado para reconhecer as telas de login.
  static const String institutionDomain = 'unisa.br';
}
