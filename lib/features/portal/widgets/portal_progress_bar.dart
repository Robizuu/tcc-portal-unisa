import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../portal_controller.dart';

/// Barra de progresso linear exibida logo abaixo da AppBar (RF04).
///
/// Heurística de Nielsen nº 1 – "Visibilidade do status do sistema":
/// o usuário precisa saber que o app está trabalhando, e não travado.
///
/// Implementa `PreferredSizeWidget` para poder ser usada no parâmetro
/// `bottom` da AppBar, que é o lugar recomendado pelo Material Design 3.
class PortalProgressBar extends StatelessWidget implements PreferredSizeWidget {
  const PortalProgressBar({super.key});

  static const double height = 3;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    // `context.select` redesenha ESTE widget apenas quando o valor
    // selecionado muda. O WebView, que está em outro ponto da árvore,
    // não é reconstruído a cada atualização de progresso.
    final isLoading = context.select<PortalController, bool>(
      (c) => c.isLoading,
    );
    final progress = context.select<PortalController, double>(
      (c) => c.progress,
    );

    // A barra some suavemente ao terminar, em vez de piscar.
    return AnimatedOpacity(
      opacity: isLoading ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: LinearProgressIndicator(
        // Com 0%, `value: null` mostra a barra "indeterminada" (animação
        // contínua). Assim há retorno visual IMEDIATO ao toque, antes de o
        // servidor responder; é aqui que a lentidão percebida mais pesa.
        value: progress == 0 ? null : progress,
        minHeight: height,
        semanticsLabel: 'Carregando página',
      ),
    );
  }
}
