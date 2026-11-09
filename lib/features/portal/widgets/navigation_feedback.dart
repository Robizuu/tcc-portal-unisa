import 'package:flutter/material.dart';

import '../portal_controller.dart';

/// Avisa o aluno quando um link sai do app ou não pode ser aberto.
///
/// Heurística de Nielsen nº 1 (visibilidade do status do sistema): sem
/// esta mensagem, o toque num link do Zoom pareceria "não fazer nada"
/// enquanto o outro app abre, e o aluno tocaria de novo.
/// Heurística nº 9 (ajudar a reconhecer e corrigir erros): se não houver
/// app capaz de abrir o link, a mensagem diz o que fazer.
///
/// Usada pelo WebView (links do portal) e pelo menu nativo (atalhos).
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
