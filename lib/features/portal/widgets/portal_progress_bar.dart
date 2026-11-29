import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../portal_controller.dart';

/// Barra de progresso de carregamento, no topo da tela (RF04).
class PortalProgressBar extends StatelessWidget implements PreferredSizeWidget {
  const PortalProgressBar({super.key});

  static const double height = 3;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    // Redesenha apenas esta barra quando o progresso muda.
    final isLoading = context.select<PortalController, bool>(
      (c) => c.isLoading,
    );
    final progress = context.select<PortalController, double>(
      (c) => c.progress,
    );

    // Some com uma transição suave ao terminar o carregamento.
    return AnimatedOpacity(
      opacity: isLoading ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: LinearProgressIndicator(
        // Com 0%, mostra a animação contínua (progresso indeterminado).
        value: progress == 0 ? null : progress,
        minHeight: height,
        semanticsLabel: 'Carregando página',
      ),
    );
  }
}
