import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../portal_controller.dart';
import 'exit_confirmation_dialog.dart';

/// Intercepta o botão/gesto "voltar" do Android (RF01 – corrige o BUG-01).
///
/// Sem este widget, o Flutter entende que a tela do portal é a primeira da
/// pilha e, ao apertar voltar, FECHA o app, pois o Flutter não sabe que
/// existe um histórico de páginas dentro do WebView.
///
/// `PopScope` é a API atual do Flutter para isso. Ela substituiu o
/// `WillPopScope` (descontinuado desde o Flutter 3.12) porque é compatível
/// com o "voltar preditivo" do Android 14+ (a animação que mostra a tela
/// anterior durante o gesto).
class PortalBackHandler extends StatelessWidget {
  const PortalBackHandler({
    super.key,
    required this.child,
    this.onExit = SystemNavigator.pop,
  });

  final Widget child;

  /// O que fazer quando o usuário confirma a saída.
  ///
  /// O padrão é `SystemNavigator.pop`, a forma recomendada de fechar um app
  /// Android: devolve o controle ao sistema, como o voltar nativo faria.
  /// NÃO usamos `exit(0)`, que mata o processo abruptamente (sem que o
  /// Android salve o estado) e é desaconselhado pela Apple, podendo causar
  /// rejeição na App Store. No iOS, `SystemNavigator.pop` não faz nada,
  /// pois lá não existe botão voltar do sistema; o diálogo nem aparece.
  /// Nos testes, este parâmetro é substituído.
  final Future<void> Function() onExit;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // `false`: o Flutter nunca fecha a tela sozinho; toda decisão passa
      // por `onPopInvokedWithResult`.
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
