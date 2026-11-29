import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';

/// Barra "Problemas para entrar?", exibida nas telas de login no lugar do
/// menu de atalhos (RF06).
class LoginHelpBar extends StatelessWidget {
  const LoginHelpBar({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.navigationColor(Theme.of(context)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          // heightFactor: 1 limita a altura da barra à altura do botão.
          child: Center(
            heightFactor: 1,
            child: TextButton.icon(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.onNavigationColor(Theme.of(context)),
              ),
              icon: const Icon(Icons.help_outline),
              label: const Text('Problemas para entrar?'),
            ),
          ),
        ),
      ),
    );
  }
}

/// Abre a folha de ajuda para o login.
///
/// [onRetry] recarrega a página; [onOpen] abre um endereço (recuperação de
/// senha ou atendimento).
Future<void> showLoginHelpSheet(
  BuildContext context, {
  required VoidCallback onRetry,
  required ValueChanged<Uri> onOpen,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      void close() => Navigator.of(sheetContext).pop();
      final textTheme = Theme.of(sheetContext).textTheme;
      final recoveryUrl = AppConfig.passwordRecoveryUrl;

      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Problemas para entrar?', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'O acesso é feito diretamente no sistema da UNISA. '
                    'Este aplicativo não vê nem armazena seu RA ou sua senha.',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Tentar novamente'),
              subtitle: const Text('Recarrega a página de acesso'),
              onTap: () {
                close();
                onRetry();
              },
            ),
            if (recoveryUrl != null)
              ListTile(
                leading: const Icon(Icons.lock_reset),
                title: const Text('Recuperar senha'),
                onTap: () {
                  close();
                  onOpen(Uri.parse(recoveryUrl));
                },
              ),
            ListTile(
              leading: const Icon(Icons.event_outlined),
              title: const Text('Agendar atendimento com a coordenação'),
              subtitle: const Text('Se o problema continuar'),
              onTap: () {
                close();
                onOpen(Uri.parse(AppConfig.supportUrl));
              },
            ),
          ],
        ),
      );
    },
  );
}
