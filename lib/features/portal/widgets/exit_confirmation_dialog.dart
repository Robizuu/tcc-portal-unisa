import 'package:flutter/material.dart';

/// Diálogo "Deseja sair do aplicativo?" (RF01).
///
/// Heurística de Nielsen nº 3 – "Controle e liberdade do usuário": um toque
/// acidental no voltar não deve fechar o app sem aviso (era o BUG-01).
///
/// Retorna `true` se o usuário confirmou a saída. Fechar o diálogo tocando
/// fora dele ou apertando voltar de novo conta como "não sair".
Future<bool> showExitConfirmationDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.exit_to_app),
      title: const Text('Sair do aplicativo?'),
      content: const Text('Você pode voltar ao portal a qualquer momento.'),
      actions: [
        // Material Design 3: a ação que NÃO destrói nada fica à esquerda,
        // e a ação principal (confirmar) fica à direita.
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
