import 'package:flutter/material.dart';

import '../portal_controller.dart';

/// Mostra uma mensagem rápida (SnackBar) quando um link abre fora do app ou
/// não pode ser aberto.
void showNavigationFeedback(BuildContext context, NavigationOutcome outcome) {
  final message = switch (outcome) {
    NavigationOutcome.loadInApp => null,
    NavigationOutcome.openedOutsideApp => 'Abrindo fora do aplicativo…',
    NavigationOutcome.failedToOpen =>
      'Não foi possível abrir este link. Para reuniões, instale o app '
          'Zoom ou um navegador.',
  };
  if (message == null) return;

  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
