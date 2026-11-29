import 'package:flutter/material.dart';

/// Exibe o diálogo "Sair do aplicativo?" (RF01).
///
/// Retorna `true` se o usuário confirmar. Tocar fora do diálogo ou apertar
/// voltar conta como "não sair".
Future<bool> showExitConfirmationDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.exit_to_app),
      title: const Text('Sair do aplicativo?'),
      content: const Text('Você pode voltar ao portal a qualquer momento.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Sair'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
