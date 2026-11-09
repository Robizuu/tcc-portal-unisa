import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/config/menu_config.dart';

/// Folha "Mais" com os atalhos secundários (RF06).
///
/// Usa um "modal bottom sheet" do Material Design 3: surge de baixo, perto
/// do polegar, e fecha arrastando para baixo ou tocando fora.
Future<void> showMoreSheet(
  BuildContext context, {
  required ValueChanged<Uri> onOpen,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      // Fecha a folha ANTES de navegar, para o aluno ver a página abrindo.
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
            // Só aparece quando a URL oficial for conhecida (ver AppConfig).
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

/// Diálogo "Sobre": deixa claro que o app NÃO é oficial e lista as
/// licenças de software de terceiros (botão "Ver licenças", gerado pelo
/// Flutter a partir dos pacotes usados, uma exigência das licenças
/// open source).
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
