import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/core/config/app_config.dart';
import 'package:portal_unisa/core/navigation/portal_shortcut.dart';
import 'package:portal_unisa/features/menu/login_help.dart';
import 'package:portal_unisa/features/menu/more_sheet.dart';
import 'package:portal_unisa/features/menu/portal_navigation.dart';

/// Widget tests do menu nativo e da ajuda de login (RF06).
void main() {
  /// Monta [child] dentro de um app mínimo.
  Future<void> montar(WidgetTester tester, Widget child) {
    return tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  }

  // Regressão do bug "bottom overflowed" ao girar o celular: a barra
  // lateral não cabia na altura útil da tela deitada.
  group('barra lateral em telas baixas', () {
    Future<void> montarRail(WidgetTester tester, {double fonte = 1}) {
      return tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(800, 300),
              textScaler: TextScaler.linear(fonte),
            ),
            child: Scaffold(
              body: Row(
                children: [
                  PortalNavigationRail(
                    selectedIndex: 0,
                    onShortcut: (_) {},
                    onMore: () {},
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('não estoura numa tela deitada baixa', (tester) async {
      tester.view.physicalSize = const Size(800, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await montarRail(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Mais'), findsOneWidget);
    });

    testWidgets('não estoura com fonte grande (acessibilidade)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await montarRail(tester, fonte: 1.5);

      expect(tester.takeException(), isNull);
    });
  });

  group('barra de navegação', () {
    testWidgets('exibe os atalhos principais e "Mais", com rótulos', (
      tester,
    ) async {
      await montar(
        tester,
        PortalNavigationBar(
          selectedIndex: 0,
          onShortcut: (_) {},
          onMore: () {},
        ),
      );

      for (final rotulo in ['Início', 'Aulas', 'Notas', 'Financeiro', 'Mais']) {
        expect(find.text(rotulo), findsOneWidget);
      }
    });

    testWidgets('tocar num atalho avisa qual foi escolhido', (tester) async {
      PortalShortcut? escolhido;
      await montar(
        tester,
        PortalNavigationBar(
          selectedIndex: 0,
          onShortcut: (s) => escolhido = s,
          onMore: () {},
        ),
      );

      await tester.tap(find.text('Notas'));

      expect(escolhido?.url, contains('/cursos-notas/notas-faltas'));
    });

    testWidgets('tocar em "Mais" não navega, só abre o "Mais"', (tester) async {
      var abriuMais = false;
      PortalShortcut? escolhido;
      await montar(
        tester,
        PortalNavigationBar(
          selectedIndex: 0,
          onShortcut: (s) => escolhido = s,
          onMore: () => abriuMais = true,
        ),
      );

      await tester.tap(find.text('Mais'));

      expect(abriuMais, isTrue);
      expect(escolhido, isNull);
    });
  });

  group('folha "Mais"', () {
    Future<List<Uri>> abrirFolha(WidgetTester tester) async {
      final abertos = <Uri>[];
      await montar(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showMoreSheet(context, onOpen: abertos.add),
            child: const Text('abrir'),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      return abertos;
    }

    testWidgets('lista os atalhos secundários e o "Sobre"', (tester) async {
      await abrirFolha(tester);

      expect(find.text('Requerimentos'), findsOneWidget);
      expect(find.text('Fale conosco'), findsOneWidget);
      expect(find.text('Avaliações'), findsOneWidget);
      expect(find.text('Sobre o aplicativo'), findsOneWidget);
    });

    testWidgets('esconde "Recuperar senha" enquanto não há URL oficial', (
      tester,
    ) async {
      await abrirFolha(tester);

      expect(AppConfig.passwordRecoveryUrl, isNull);
      expect(find.text('Recuperar senha'), findsNothing);
    });

    testWidgets('tocar num item fecha a folha e abre o endereço', (
      tester,
    ) async {
      final abertos = await abrirFolha(tester);

      await tester.tap(find.text('Requerimentos'));
      await tester.pumpAndSettle();

      expect(find.text('Requerimentos'), findsNothing);
      expect(abertos.single.path, '/requerimentos/create');
    });

    testWidgets('"Sobre" informa que o app não é oficial', (tester) async {
      await abrirFolha(tester);

      await tester.tap(find.text('Sobre o aplicativo'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Não é um aplicativo oficial'),
        findsOneWidget,
      );
    });
  });

  group('ajuda de login', () {
    testWidgets('a barra oferece "Problemas para entrar?"', (tester) async {
      var tocou = false;
      await montar(tester, LoginHelpBar(onPressed: () => tocou = true));

      await tester.tap(find.text('Problemas para entrar?'));

      expect(tocou, isTrue);
    });

    // Regressão do bug encontrado no CT-RF06-06: na posição real
    // (bottomNavigationBar), a barra crescia até ocupar a tela inteira e
    // escondia o formulário de login do portal.
    testWidgets('na base da tela, a barra NÃO esconde a página', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: const SizedBox.expand(key: Key('pagina')),
            bottomNavigationBar: LoginHelpBar(onPressed: () {}),
          ),
        ),
      );

      final alturaTela = tester.getSize(find.byType(Scaffold)).height;
      final alturaBarra = tester.getSize(find.byType(LoginHelpBar)).height;
      final alturaPagina = tester
          .getSize(find.byKey(const Key('pagina')))
          .height;

      // A barra deve ter a altura de um botão, não da tela.
      expect(alturaBarra, lessThan(100));
      // A página do portal continua com quase toda a tela.
      expect(alturaPagina, greaterThan(alturaTela * 0.8));
    });

    testWidgets('a folha tranquiliza sobre a senha e oferece caminhos', (
      tester,
    ) async {
      var recarregou = false;
      final abertos = <Uri>[];
      await montar(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showLoginHelpSheet(
              context,
              onRetry: () => recarregou = true,
              onOpen: abertos.add,
            ),
            child: const Text('ajuda'),
          ),
        ),
      );
      await tester.tap(find.text('ajuda'));
      await tester.pumpAndSettle();

      expect(find.textContaining('não vê nem armazena'), findsOneWidget);

      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(recarregou, isTrue);

      await tester.tap(find.text('ajuda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agendar atendimento com a coordenação'));
      await tester.pumpAndSettle();
      expect(abertos.single.toString(), AppConfig.supportUrl);
    });
  });
}
