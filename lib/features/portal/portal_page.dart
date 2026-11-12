import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/navigation/portal_shortcut.dart';
import '../../core/theme/app_theme.dart';
import '../error/error_kind.dart';
import '../error/portal_error_view.dart';
import '../menu/login_help.dart';
import '../menu/more_sheet.dart';
import '../menu/portal_navigation.dart';
import 'portal_controller.dart';
import 'widgets/navigation_feedback.dart';
import 'widgets/portal_back_handler.dart';
import 'widgets/portal_progress_bar.dart';
import 'widgets/portal_web_view.dart';
import 'widgets/screen_insets.dart';

/// Tela principal: exibe o portal acadêmico dentro do WebView.
///
/// Responsabilidade desta classe: MONTAR a tela e criar o
/// [PortalController]. A lógica fica no controller, os detalhes do WebView
/// em [PortalWebView] e o menu em features/menu/.
class PortalPage extends StatelessWidget {
  const PortalPage({super.key});

  @override
  Widget build(BuildContext context) {
    // O Provider cria o controller junto com a tela e chama dispose()
    // automaticamente quando a tela sai da árvore de widgets.
    return ChangeNotifierProvider(
      // start(): verifica a conexão ao abrir (RF09) e passa a acompanhar
      // a rede para a reconexão automática (RF03).
      create: (_) => PortalController()..start(),
      // RF01: intercepta o botão voltar antes que ele feche o app.
      child: const PortalBackHandler(child: _PortalLayout()),
    );
  }
}

/// Layout da tela, que se adapta a três situações (RF06):
///
/// | Situação                         | Navegação exibida               |
/// |----------------------------------|---------------------------------|
/// | tela de login                    | botão "Problemas para entrar?"  |
/// | celular em pé (< 600dp)          | barra inferior                  |
/// | celular deitado / tablet         | barra lateral                   |
/// | teclado aberto                   | nenhuma (libera espaço)         |
///
/// Não há AppBar: o cabeçalho do próprio portal já identifica o app, e uma
/// AppBar somada à barra inferior apertaria demais o conteúdo.
class _PortalLayout extends StatelessWidget {
  const _PortalLayout();

  @override
  Widget build(BuildContext context) {
    final isOnLoginPage = context.select<PortalController, bool>(
      (c) => c.isOnLoginPage,
    );
    final selectedIndex = context.select<PortalController, int>(
      (c) => c.selectedIndex,
    );
    final webViewGeneration = context.select<PortalController, int>(
      (c) => c.webViewGeneration,
    );
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final useRail = useNavigationRail(MediaQuery.sizeOf(context));
    final showMenu = !isOnLoginPage && !keyboardOpen;

    Widget? bottomBar;
    if (!keyboardOpen && isOnLoginPage) {
      bottomBar = LoginHelpBar(onPressed: () => _openLoginHelp(context));
    } else if (showMenu && !useRail) {
      bottomBar = PortalNavigationBar(
        selectedIndex: selectedIndex,
        onShortcut: (s) => _open(context, s.uri),
        onMore: () => showMoreSheet(context, onOpen: (u) => _open(context, u)),
      );
    }

    final theme = Theme.of(context);

    // Etapa 9: aparência das barras do sistema (ícones claros/escuros,
    // sem a película sobre a navegação de 3 botões).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemUiStyle(theme),
      child: Scaffold(
        // As bordas que nenhuma barra cobre (ex.: a lateral dos botões do
        // Android com o celular deitado) ficam da mesma cor da barra de abas.
        backgroundColor: AppTheme.navigationColor(theme),
        body: Column(
          children: [
            // Faixa atrás da barra de status: com a tela inteira desenhada
            // pelo app (Android 15+), é ela que dá a cor do topo.
            ColoredBox(
              color: AppTheme.statusBarColor(theme),
              child: SizedBox(
                width: double.infinity,
                height: MediaQuery.paddingOf(context).top,
              ),
            ),
            Expanded(
              child: _content(
                context,
                selectedIndex,
                webViewGeneration,
                showMenu,
                useRail,
              ),
            ),
          ],
        ),
        bottomNavigationBar: bottomBar,
      ),
    );
  }

  /// Menu lateral (se houver) + camadas do portal.
  Widget _content(
    BuildContext context,
    int selectedIndex,
    int webViewGeneration,
    bool showMenu,
    bool useRail,
  ) {
    final media = MediaQuery.of(context);
    final navigationColor = AppTheme.navigationColor(Theme.of(context));

    // Celular deitado: o menu fica no "embaixo" FÍSICO do aparelho, como a
    // barra de 3 botões do Android (ver screen_insets.dart).
    final cutouts = cutoutDepths(media.size, media.displayFeatures);
    final railSide = physicalBottomSide(
      cutoutLeft: cutouts.left,
      cutoutRight: cutouts.right,
      paddingLeft: media.padding.left,
      paddingRight: media.padding.right,
    );
    final rail = showMenu && useRail
        ? PortalNavigationRail(
            selectedIndex: selectedIndex,
            onShortcut: (s) => _open(context, s.uri),
            onMore: () =>
                showMoreSheet(context, onOpen: (u) => _open(context, u)),
          )
        : null;

    // Faixas laterais que o sistema reserva (câmera, botões do Android):
    // na cor do menu, completando a moldura azul (claro) ou escura (escuro).
    Widget strip(double width) => ColoredBox(
      color: navigationColor,
      child: SizedBox(width: width, height: double.infinity),
    );

    return SafeArea(
      top: false,
      // As laterais são tratadas pelas faixas acima, e não pelo SafeArea.
      left: false,
      right: false,
      // Remove o espaço lateral já ocupado pelas faixas, para a barra
      // lateral e a tela de erro não o somarem de novo.
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        removeRight: true,
        child: Row(
          children: [
            // A estrutura da Row é SEMPRE [faixa, menu ou vazio, WebView,
            // menu ou vazio, faixa], com o WebView sempre na mesma posição.
            // Se ele mudasse de posição na lista, o Flutter poderia recriá-lo
            // ao girar a tela, recarregando a página e quebrando o RF02.
            strip(media.padding.left),
            (railSide == RailSide.left ? rail : null) ??
                const SizedBox.shrink(),
            // Camadas, de baixo para cima: WebView → tela de erro (RF03) →
            // aviso de lentidão → barra de progresso (RF04). A barra fica
            // SOBRE o topo do portal, em vez de empurrá-lo para baixo: sem
            // "pulo" no conteúdo quando ela aparece e some.
            Expanded(
              child: Stack(
                children: [
                  // A chave muda só se o WebView cair: aí o Flutter cria um
                  // novo, aberto na última página vista. Em qualquer outra
                  // situação (inclusive girar a tela) ele é preservado.
                  PortalWebView(
                    key: ValueKey(webViewGeneration),
                    initialUrl: context.read<PortalController>().restoreUrl,
                  ),
                  const _ErrorLayer(),
                  const _SlowLoadingLayer(),
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: PortalProgressBar(),
                  ),
                ],
              ),
            ),
            (railSide == RailSide.right ? rail : null) ??
                const SizedBox.shrink(),
            strip(media.padding.right),
          ],
        ),
      ),
    );
  }

  /// Abre um atalho e avisa o aluno se ele saiu do app ou falhou.
  Future<void> _open(BuildContext context, Uri url) async {
    final outcome = await context.read<PortalController>().openShortcut(url);
    if (context.mounted) showNavigationFeedback(context, outcome);
  }

  void _openLoginHelp(BuildContext context) {
    showLoginHelpSheet(
      context,
      onRetry: context.read<PortalController>().reload,
      onOpen: (u) => _open(context, u),
    );
  }
}

/// Camada da tela de erro (RF03): só aparece quando há erro.
class _ErrorLayer extends StatelessWidget {
  const _ErrorLayer();

  @override
  Widget build(BuildContext context) {
    final error = context.select<PortalController, PortalErrorKind?>(
      (c) => c.error,
    );
    if (error == null) return const SizedBox.shrink();

    final controller = context.read<PortalController>();
    return Positioned.fill(
      child: PortalErrorView(
        kind: error,
        onRetry: () => _retry(context),
        // Atendimento só faz sentido quando o problema é da instituição.
        onSupport: error == PortalErrorKind.serverError
            ? () => controller.openShortcut(Uri.parse(AppConfig.supportUrl))
            : null,
      ),
    );
  }
}

/// Camada do aviso de lentidão: só aparece se a página passar de
/// [PortalController.slowLoadThreshold] sem terminar de carregar.
class _SlowLoadingLayer extends StatelessWidget {
  const _SlowLoadingLayer();

  @override
  Widget build(BuildContext context) {
    final isSlow = context.select<PortalController, bool>((c) => c.isSlow);
    if (!isSlow) return const SizedBox.shrink();

    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: SlowLoadingHint(onRetry: () => _retry(context)),
    );
  }
}

/// "Tentar novamente": se continuar sem rede, avisa em vez de falhar calado.
Future<void> _retry(BuildContext context) async {
  final retried = await context.read<PortalController>().retry();
  if (!retried && context.mounted) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Ainda sem conexão com a internet.')),
      );
  }
}
