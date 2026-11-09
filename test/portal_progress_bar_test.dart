import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:portal_unisa/features/portal/portal_controller.dart';
import 'package:portal_unisa/features/portal/widgets/portal_progress_bar.dart';

/// Widget tests da barra de progresso (RF04).
void main() {
  late PortalController controller;

  setUp(() => controller = PortalController());
  tearDown(() => controller.dispose());

  /// Monta só a barra, com o controller injetado pelo Provider.
  Future<void> montarBarra(WidgetTester tester) {
    return tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(home: Scaffold(body: PortalProgressBar())),
      ),
    );
  }

  LinearProgressIndicator barra(WidgetTester tester) =>
      tester.widget(find.byType(LinearProgressIndicator));

  double opacidade(WidgetTester tester) =>
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

  testWidgets('com 0% mostra a animação indeterminada', (tester) async {
    await montarBarra(tester);

    expect(barra(tester).value, isNull);
    expect(opacidade(tester), 1);
  });

  testWidgets('acompanha o progresso informado pelo WebView', (tester) async {
    await montarBarra(tester);

    controller.onProgressChanged(60);
    await tester.pump();

    expect(barra(tester).value, closeTo(0.6, 0.001));

    // O progresso também inicia o cronômetro do aviso de lentidão (Etapa 5);
    // encerra o carregamento para o teste não terminar com ele rodando.
    controller.onLoadFinished(null);
  });

  testWidgets('fica invisível quando o carregamento termina', (tester) async {
    await montarBarra(tester);

    controller.onLoadFinished(null);
    await tester.pumpAndSettle();

    expect(opacidade(tester), 0);
  });

  testWidgets('tem rótulo para leitores de tela', (tester) async {
    await montarBarra(tester);

    expect(barra(tester).semanticsLabel, 'Carregando página');
  });
}
