import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/config/menu_config.dart';

/// Abre a folha "Mais", com os atalhos secundários (RF06).
///
/// [onOpen] é chamado com o endereço escolhido, depois de a folha fechar.
Future<void> showMoreSheet(
  BuildContext context, {
  required ValueChanged<Uri> onOpen,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      // Fecha a folha e abre o endereço.
      void open(Uri uri) {
        Navigator.of(sheetContext).pop();
        onOpen(uri);
      }

      final recoveryUrl = AppConfig.passwordRecoveryUrl;

      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final s in MenuConfig.more)
              ListTile(
                leading: Icon(s.icon),
                title: Text(s.label),
                onTap: () => open(s.uri),
              ),
            // Aparece apenas quando a URL estiver configurada.
            if (recoveryUrl != null)
              ListTile(
                leading: const Icon(Icons.lock_reset),
                title: const Text('Recuperar senha'),
                onTap: () => open(Uri.parse(recoveryUrl)),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Sobre o aplicativo'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                showAppAboutDialog(context);
              },
            ),
          ],
        ),
      );
    },
  );
}

/// Diálogo "Sobre": informa que o app não é oficial e lista as licenças dos
/// pacotes utilizados.
void showAppAboutDialog(BuildContext context) {
  showAboutDialog(
    context: context,
    applicationName: AppConfig.appName,
    applicationIcon: const Icon(Icons.school, size: 40),
    applicationLegalese:
        'Projeto acadêmico desenvolvido como Trabalho de Conclusão de Curso. '
        'Não é um aplicativo oficial e não tem vínculo com a UNISA. '
        'Todo o conteúdo exibido pertence à instituição e é carregado '
        'diretamente do portal oficial.\n\n'
        'Este aplicativo não lê nem armazena seu RA, sua senha ou os dados '
        'das páginas.',
  );
}
