import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../portal_controller.dart';

/// O WebView que exibe o portal acadêmico.
///
/// Este widget apenas REPASSA os eventos do WebView para o
/// [PortalController]; ele não guarda estado próprio. Usa `context.read`
/// (e não `watch`), então nunca é reconstruído quando o estado muda:
/// reconstruir um WebView é caro e poderia recarregar a página.
class PortalWebView extends StatelessWidget {
  const PortalWebView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<PortalController>();

    return InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri(AppConfig.portalHomeUrl)),
      initialSettings: _settings,
      onWebViewCreated: controller.attachWebView,
      onLoadStart: (_, url) => controller.onLoadStarted(url),
      onProgressChanged: (_, percent) => controller.onProgressChanged(percent),
      onLoadStop: (_, url) => controller.onLoadFinished(url),
    );
  }

  /// Configurações do WebView. Cada item está justificado por um requisito.
  static final InAppWebViewSettings _settings = InAppWebViewSettings(
    // RNF03 – Desempenho: usa o cache HTTP padrão. Imagens, CSS e scripts
    // já baixados são reaproveitados conforme as regras do próprio servidor
    // (cabeçalhos Cache-Control). Não forçamos cache "agressivo" para não
    // exibir notas ou avisos desatualizados.
    cacheEnabled: true,
    cacheMode: CacheMode.LOAD_DEFAULT,

    // Cookies de terceiros: necessários para conteúdos incorporados de
    // outros domínios (ex.: vídeos do YouTube, avaliações do Grupo A) que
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
