import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';

import '../portal_controller.dart';
import 'navigation_feedback.dart';

/// WebView que exibe o portal acadêmico.
///
/// Repassa os eventos do WebView ao [PortalController]. Usa `context.read`,
/// por isso não é reconstruído quando o estado muda.
class PortalWebView extends StatelessWidget {
  const PortalWebView({super.key, required this.initialUrl});

  /// Página carregada quando o WebView é criado.
  final Uri initialUrl;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<PortalController>();

    return InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri.uri(initialUrl)),
      initialSettings: _settings,
      onWebViewCreated: controller.attachWebView,
      onLoadStart: (_, url) => controller.onLoadStarted(url),
      onProgressChanged: (_, percent) => controller.onProgressChanged(percent),
      onLoadStop: (_, url) => controller.onLoadFinished(url),
      // Endereço atual: marca a aba ativa e reconhece a tela de login.
      onUpdateVisitedHistory: (_, url, _) => controller.onUrlChanged(url),
      // Cada navegação é avaliada antes de acontecer (dentro ou fora do app).
      shouldOverrideUrlLoading: (_, action) async {
        final outcome = await controller.onNavigationRequested(
          action.request.url,
          isMainFrame: action.isForMainFrame,
        );
        if (context.mounted) showNavigationFeedback(context, outcome);
        return outcome == NavigationOutcome.loadInApp
            ? NavigationActionPolicy.ALLOW
            : NavigationActionPolicy.CANCEL;
      },
      // Erros de rede e respostas HTTP de erro.
      onReceivedError: (_, request, error) => controller.onWebError(
        isMainFrame: request.isForMainFrame ?? true,
        type: error.type,
      ),
      onReceivedHttpError: (_, request, response) => controller.onHttpError(
        isMainFrame: request.isForMainFrame ?? true,
        statusCode: response.statusCode,
      ),
      // Queda do processo que desenha as páginas: o WebView é recriado.
      onRenderProcessGone: (_, _) {
        controller.onRenderProcessGone();
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('A página parou de responder e foi recarregada.'),
          ),
        );
      },
    );
  }

  /// Configurações do WebView.
  static final InAppWebViewSettings _settings = InAppWebViewSettings(
    // Habilita o shouldOverrideUrlLoading.
    useShouldOverrideUrlLoading: true,

    // Habilita o onRenderProcessGone (sem ele, o Android fecha o app quando
    // o processo das páginas cai).
    useOnRenderProcessGone: true,

    // Cache HTTP padrão, conforme as regras de cada servidor.
    cacheEnabled: true,
    cacheMode: CacheMode.LOAD_DEFAULT,

    // Cookies de terceiros, usados por conteúdos incorporados (vídeos,
    // avaliações). Ficam apenas no armazenamento do WebView.
    thirdPartyCookiesEnabled: true,

    // Bloqueia recursos HTTP dentro de páginas HTTPS.
    mixedContentMode: MixedContentMode.MIXED_CONTENT_NEVER_ALLOW,

    // iOS: vídeos tocam dentro da página.
    allowsInlineMediaPlayback: true,

    // iOS: permite inspecionar o WebView pelo Safari, apenas em debug.
    isInspectable: kDebugMode,
  );
}
