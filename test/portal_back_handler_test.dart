import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:portal_unisa/features/portal/portal_controller.dart';
import 'package:portal_unisa/features/portal/widgets/portal_back_handler.dart';

/// Controller "falso": simula um WebView com ou sem histórico, sem precisar
/// do WebView nativo (que não existe no ambiente de testes).
class FakePortalController extends PortalController {
  FakePortalController({required this.hasHistory});

  final bool hasHistory;
  int goBackCalls = 0;

  @override
  Future<bool> tryGoBackInWebView() async {
    if (!hasHistory) return false;
    goBackCalls++;
    return true;
  }
}

/// Widget tests do botão voltar (RF01 / BUG-01).
void main() {
  late int exitCalls;

  setUp(() => exitCalls = 0);

  Future<void> montarTela(WidgetTester tester, PortalController controller) {
    return tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          home: PortalBackHandler(
            onExit: () async => exitCalls++,
            child: const Scaffold(body: Text('portal')),
          ),
        ),
      ),
    );
  }

  /// Simula o botão/gesto voltar do Android.
  Future<void> apertarVoltar(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('com histórico: volta no WebView e NÃO fecha o app', (
    tester,
  ) async {
    final controller = FakePortalController(hasHistory: true);
    await montarTela(tester, controller);

    await apertarVoltar(tester);

    expect(controller.goBackCalls, 1);
    expect(find.text('Sair do aplicativo?'), findsNothing);
    expect(exitCalls, 0);
  });

  testWidgets('sem histórico: exibe o diálogo de confirmação', (tester) async {
    await montarTela(tester, FakePortalController(hasHistory: false));

    await apertarVoltar(tester);

    expect(find.text('Sair do aplicativo?'), findsOneWidget);
    expect(exitCalls, 0);
  });

  testWidgets('"Cancelar" fecha o diálogo e mantém o app aberto', (
    tester,
  ) async {
    await montarTela(tester, FakePortalController(hasHistory: false));

    await apertarVoltar(tester);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Sair do aplicativo?'), findsNothing);
    expect(find.text('portal'), findsOneWidget);
    expect(exitCalls, 0);
  });

  testWidgets('"Sair" fecha o aplicativo', (tester) async {
    await montarTela(tester, FakePortalController(hasHistory: false));

    await apertarVoltar(tester);
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(exitCalls, 1);
  });

  testWidgets('voltar com o diálogo aberto só fecha o diálogo', (tester) async {
    await montarTela(tester, FakePortalController(hasHistory: false));

    await apertarVoltar(tester);
    await apertarVoltar(tester);

    expect(find.text('Sair do aplicativo?'), findsNothing);
    expect(exitCalls, 0);
  });
}
