import 'package:flutter/widgets.dart';

import '../../features/portal/portal_page.dart';

/// Rotas nomeadas do aplicativo.
///
/// Usamos o Navigator "clássico" com rotas nomeadas em vez de pacotes como
/// go_router: o app tem poucas telas nativas (splash, portal, erro) e a
/// navegação "de verdade" acontece DENTRO do WebView. Um roteador mais
/// sofisticado seria arquitetura excessiva para este projeto.
abstract final class AppRoutes {
  static const String portal = '/portal';
  // A rota da splash será adicionada na Etapa 5 (RF09).

  /// Rota exibida ao abrir o app.
  static const String initial = portal;

  static Map<String, WidgetBuilder> get routes => <String, WidgetBuilder>{
        portal: (_) => const PortalPage(),
      };
}
