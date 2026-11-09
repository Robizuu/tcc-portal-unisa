import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';

import '../portal_controller.dart';
import 'navigation_feedback.dart';

/// O WebView que exibe o portal acadêmico.
///
/// Este widget apenas REPASSA os eventos do WebView para o
/// [PortalController]; ele não guarda estado próprio. Usa `context.read`
/// (e não `watch`), então nunca é reconstruído quando o estado muda:
/// reconstruir um WebView é caro e poderia recarregar a página.
class PortalWebView extends StatelessWidget {
  const PortalWebView({super.key, required this.initialUrl});

  /// Página carregada quando o WebView é criado: a inicial do portal ou,
  /// se o WebView foi recriado após uma queda, a última página vista.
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
      // RF06: acompanha a página atual para marcar a aba ativa do menu e
      // reconhecer a tela de login.
      onUpdateVisitedHistory: (_, url, _) => controller.onUrlChanged(url),
      // RF08: cada navegação passa pelo controller ANTES de acontecer.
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
      // RF03: erros de rede/conexão e respostas HTTP de erro.
      onReceivedError: (_, request, error) => controller.onWebError(
        isMainFrame: request.isForMainFrame ?? true,
        type: error.type,
      ),
      onReceivedHttpError: (_, request, response) => controller.onHttpError(
        isMainFrame: request.isForMainFrame ?? true,
        statusCode: response.statusCode,
      ),
      // Queda do processo de renderização: recria o WebView em vez de
      // deixar o Android fechar o app (exige useOnRenderProcessGone).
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

  /// Configurações do WebView. Cada item está justificado por um requisito.
  static final InAppWebViewSettings _settings = InAppWebViewSettings(
    // RF08: ativa o shouldOverrideUrlLoading, que permite decidir se cada
    // link abre dentro ou fora do app. Desligado por padrão no plugin.
    useShouldOverrideUrlLoading: true,

    // Robustez: avisa o app quando o processo que desenha as páginas cai.
    // Sem isso, o Android encerra o app inteiro nessa situação.
    useOnRenderProcessGone: true,

    // RNF03 – Desempenho: usa o cache HTTP padrão. Imagens, CSS e scripts
    // já baixados são reaproveitados conforme as regras do próprio servidor
    // (cabeçalhos Cache-Control). Não forçamos cache "agressivo" para não
    // exibir notas ou avisos desatualizados.
    cacheEnabled: true,
    cacheMode: CacheMode.LOAD_DEFAULT,

    // Cookies de terceiros: necessários para conteúdos incorporados de
    // outros domínios (ex.: vídeos do Vimeo, avaliações do Grupo A) que
    // dependem de cookie próprio. Os cookies ficam somente no armazenamento
    // padrão do WebView; o app não os lê (RNF01).
    thirdPartyCookiesEnabled: true,

    // RNF01 – Segurança: nunca carregar recursos HTTP dentro de uma página
    // HTTPS (conteúdo misto). É o padrão do Android, declarado explicitamente.
    mixedContentMode: MixedContentMode.MIXED_CONTENT_NEVER_ALLOW,

    // Preparação do RF05 (iOS): vídeos tocam dentro da página, sem forçar o
    // player nativo em tela cheia logo no primeiro toque.
    allowsInlineMediaPlayback: true,

    // Permite inspecionar o WebView pelo Safari (iOS 16.4+) só em debug.
    // No Android, o equivalente é ativado no main.dart.
    isInspectable: kDebugMode,
  );
}
