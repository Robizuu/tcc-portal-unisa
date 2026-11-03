import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import 'portal_controller.dart';
import 'widgets/portal_back_handler.dart';
import 'widgets/portal_progress_bar.dart';
import 'widgets/portal_web_view.dart';

/// Tela principal: exibe o portal acadêmico dentro do WebView.
///
/// Responsabilidade desta classe: MONTAR a tela (AppBar, barra de
/// progresso, WebView) e criar o [PortalController]. A lógica fica no
/// controller e os detalhes do WebView ficam em [PortalWebView].
class PortalPage extends StatelessWidget {
  const PortalPage({super.key});

  @override
  Widget build(BuildContext context) {
    // O Provider cria o controller junto com a tela e chama dispose()
    // automaticamente quando a tela sai da árvore de widgets.
    return ChangeNotifierProvider(
      create: (_) => PortalController(),
      // RF01: intercepta o botão voltar antes que ele feche o app.
      child: PortalBackHandler(
        child: Scaffold(
          appBar: AppBar(
            title: const Text(AppConfig.appName),
            // RF04: a barra fica colada na base da AppBar, sempre visível.
            bottom: const PortalProgressBar(),
          ),
          // SafeArea (só embaixo): no Android 15+ o app ocupa a tela inteira
          // ("edge-to-edge"); sem isso, a barra de gestos do sistema cobriria
          // botões do rodapé do portal. O topo já é protegido pela AppBar.
          body: const SafeArea(
            top: false,
            child: PortalWebView(),
          ),
        ),
      ),
    );
  }
}
