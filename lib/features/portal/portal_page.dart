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

/// Tela principal: o portal dentro do WebView, com o menu de navegação.
class PortalPage extends StatelessWidget {
  const PortalPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Cria o controller junto com a tela; start() verifica a conexão e
    // passa a acompanhar a rede.
    return ChangeNotifierProvider(
      create: (_) => PortalController()..start(),
      child: const PortalBackHandler(child: _PortalLayout()),
    );
  }
}

/// Layout da tela. A navegação exibida depende da situação:
///
/// - tela de login: barra "Problemas para entrar?";
/// - celular em pé: barra inferior;
/// - celular deitado ou tablet: barra lateral;
/// - teclado aberto: nenhuma.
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

    // Aparência das barras do sistema.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemUiStyle(theme),
      child: Scaffold(
        // Bordas não cobertas por barras ficam na cor do menu.
        backgroundColor: AppTheme.navigationColor(theme),
        body: Column(
          children: [
            // Faixa colorida atrás da barra de status.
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

  /// Conteúdo da tela: faixas laterais, menu lateral (se houver) e as
  /// camadas do portal.
  Widget _content(
    BuildContext context,
    int selectedIndex,
    int webViewGeneration,
    bool showMenu,
    bool useRail,
  ) {
    final media = MediaQuery.of(context);
    final navigationColor = AppTheme.navigationColor(Theme.of(context));

    // Lado do menu lateral: o "embaixo" físico do aparelho.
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

    // Faixa lateral reservada pelo sistema (câmera, botões), na cor do menu.
    Widget strip(double width) => ColoredBox(
      color: navigationColor,
      child: SizedBox(width: width, height: double.infinity),
    );

    return SafeArea(
      top: false,
      // As laterais são ocupadas pelas faixas.
      left: false,
      right: false,
      // Evita que o menu e a tela de erro somem o espaço lateral de novo.
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        removeRight: true,
        child: Row(
          children: [
            // Estrutura fixa [faixa, menu?, WebView, menu?, faixa]: o WebView
            // fica sempre na mesma posição e não é recriado ao girar a tela.
            strip(media.padding.left),
            (railSide == RailSide.left ? rail : null) ??
                const SizedBox.shrink(),
            // Camadas, de baixo para cima: WebView, tela de erro, aviso de
            // lentidão e barra de progresso.
            Expanded(
              child: Stack(
                children: [
                  // A chave só muda se o WebView cair; então ele é recriado
                  // na última página vista.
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

  /// Abre um atalho e mostra o aviso correspondente.
  Future<void> _open(BuildContext context, Uri url) async {
    final outcome = await context.read<PortalController>().openShortcut(url);
    if (context.mounted) showNavigationFeedback(context, outcome);
  }

  /// Abre a folha de ajuda do login.
  void _openLoginHelp(BuildContext context) {
    showLoginHelpSheet(
      context,
      onRetry: context.read<PortalController>().reload,
      onOpen: (u) => _open(context, u),
    );
  }
}

/// Camada da tela de erro: aparece apenas quando há erro.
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
        // "Agendar atendimento" apenas no erro do servidor.
        onSupport: error == PortalErrorKind.serverError
            ? () => controller.openShortcut(Uri.parse(AppConfig.supportUrl))
            : null,
      ),
    );
  }
}

/// Camada do aviso de lentidão: aparece quando o carregamento passa de
/// [PortalController.slowLoadThreshold].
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

/// Ação "Tentar novamente"; avisa se o celular continua sem rede.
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
