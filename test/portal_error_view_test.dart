import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/features/error/error_kind.dart';
import 'package:portal_unisa/features/error/portal_error_view.dart';

/// Widget tests da tela de erro e do aviso de lentidão (RF03).
void main() {
  Future<void> montar(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

  testWidgets('mostra ícone, título, explicação e "Tentar novamente"', (
    tester,
  ) async {
    var tentou = false;
    await montar(
      tester,
      PortalErrorView(
        kind: PortalErrorKind.noInternet,
        onRetry: () => tentou = true,
      ),
    );

    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    expect(find.text('Você está sem internet'), findsOneWidget);
    expect(find.textContaining('Wi-Fi'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    expect(tentou, isTrue);
  });

  testWidgets('sem "Agendar atendimento" quando o problema é do aluno', (
    tester,
  ) async {
    await montar(
      tester,
      PortalErrorView(kind: PortalErrorKind.noInternet, onRetry: () {}),
    );

    expect(find.text('Agendar atendimento'), findsNothing);
  });

  testWidgets('erro do servidor oferece "Agendar atendimento"', (tester) async {
    var agendou = false;
    await montar(
      tester,
      PortalErrorView(
        kind: PortalErrorKind.serverError,
        onRetry: () {},
        onSupport: () => agendou = true,
      ),
    );

    expect(find.textContaining('não no seu celular'), findsOneWidget);
    await tester.tap(find.text('Agendar atendimento'));
    expect(agendou, isTrue);
  });

  testWidgets('aviso de lentidão oferece tentar de novo', (tester) async {
    var tentou = false;
    await montar(tester, SlowLoadingHint(onRetry: () => tentou = true));

    expect(find.textContaining('demorando'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    expect(tentou, isTrue);
  });
}
