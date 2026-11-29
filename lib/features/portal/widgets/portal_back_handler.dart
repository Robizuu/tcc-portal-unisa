import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../portal_controller.dart';
import 'exit_confirmation_dialog.dart';

/// Intercepta o botão/gesto "voltar" do Android (RF01).
///
/// Volta uma página no WebView; na tela inicial, pergunta se o usuário quer
/// sair do app.
class PortalBackHandler extends StatelessWidget {
  const PortalBackHandler({
    super.key,
    required this.child,
    this.onExit = SystemNavigator.pop,
  });

  final Widget child;

  /// Executado quando o usuário confirma a saída. Por padrão, fecha o app
  /// devolvendo o controle ao sistema (`SystemNavigator.pop`).
  final Future<void> Function() onExit;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // O Flutter não fecha a tela sozinho; a decisão fica no callback.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;

        final controller = context.read<PortalController>();
        final wentBack = await controller.tryGoBackInWebView();
        if (wentBack || !context.mounted) return;

        final shouldExit = await showExitConfirmationDialog(context);
        if (shouldExit) await onExit();
      },
      child: child,
    );
  }
}
