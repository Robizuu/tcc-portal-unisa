import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/core/config/menu_config.dart';
import 'package:portal_unisa/core/navigation/portal_shortcut.dart';

/// Testes de unidade das regras do menu nativo (RF06).
///
/// As URLs usadas são as coletadas no log de navegação do app real.
void main() {
  group('destinationIndexFor (aba ativa)', () {
    int? aba(String url) => destinationIndexFor(
      Uri.parse(url),
      primary: MenuConfig.primary,
      more: MenuConfig.more,
    );
    final mais = MenuConfig.primary.length;

    test('cada página principal marca sua própria aba', () {
      expect(aba('https://portalaluno.unisa.br/inicio'), 0);
      expect(aba('https://digital.unisa.br/'), 1);
      expect(aba('https://portalaluno.unisa.br/cursos-notas/notas-faltas'), 2);
      expect(aba('https://portalaluno.unisa.br/financeiro/pagamentos'), 3);
    });

    test('páginas internas de uma seção marcam a aba da seção', () {
      // Aula dentro do Moodle → "Aulas".
      expect(aba('https://digital.unisa.br/mod/page/view.php?id=1890490'), 1);
      // Lista de disciplinas do portal, que leva ao Moodle → "Aulas".
      expect(aba('https://portalaluno.unisa.br/disciplinas-virtuais'), 1);
      // Outra página do financeiro → "Financeiro".
      expect(aba('https://portalaluno.unisa.br/financeiro/boletos'), 3);
    });

    test('itens secundários marcam a aba "Mais"', () {
      expect(aba('https://portalaluno.unisa.br/requerimentos/create'), mais);
      expect(aba('https://portalaluno.unisa.br/minha-area/fale-conosco'), mais);
      expect(aba('https://www.agendamentocoordenacaounisa.com/'), mais);
      expect(aba('https://avalia.grupoa.com.br/Aluno'), mais);
      // Página do portal que leva às avaliações (decisão de projeto: opção A).
      expect(aba('https://portalaluno.unisa.br/avaliacoes'), mais);
    });

    test('páginas fora dos atalhos não marcam nenhuma aba', () {
      expect(aba('https://portalaluno.unisa.br/minha-area/perfil'), isNull);
      expect(aba('https://www.google.com/'), isNull);
      expect(
        destinationIndexFor(
          null,
          primary: MenuConfig.primary,
          more: MenuConfig.more,
        ),
        isNull,
      );
    });
  });

  group('isLoginPage', () {
    bool login(String url) => isLoginPage(
      Uri.parse(url),
      institutionDomain: MenuConfig.institutionDomain,
    );

    test('reconhece o login do portal e do Moodle', () {
      expect(login('https://portalaluno.unisa.br/login/prelogin'), isTrue);
      expect(login('https://digital.unisa.br/login/index.php'), isTrue);
    });

    test('páginas comuns não são login', () {
      expect(login('https://portalaluno.unisa.br/inicio'), isFalse);
      expect(login('https://digital.unisa.br/'), isFalse);
    });

    test('"/login" em outro domínio não é o login da instituição', () {
      expect(login('https://www.google.com/login'), isFalse);
    });
  });

  group('useNavigationRail (responsividade)', () {
    test('celular em pé usa barra inferior', () {
      expect(useNavigationRail(const Size(393, 851)), isFalse);
    });

    test('celular deitado e tablet usam barra lateral', () {
      expect(useNavigationRail(const Size(851, 393)), isTrue);
      expect(useNavigationRail(const Size(800, 1280)), isTrue);
    });
  });

  test('todos os atalhos apontam para endereços HTTPS válidos', () {
    for (final s in [...MenuConfig.primary, ...MenuConfig.more]) {
      expect(s.uri.scheme, 'https', reason: s.label);
      // O atalho deve marcar a própria aba ao ser aberto.
      expect(s.matches(s.uri), isTrue, reason: s.label);
    }
  });
}
