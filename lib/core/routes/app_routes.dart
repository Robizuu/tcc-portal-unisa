import 'package:flutter/widgets.dart';

import '../../features/portal/portal_page.dart';

/// Rotas nomeadas do aplicativo.
abstract final class AppRoutes {
  static const String portal = '/portal';

  /// Rota exibida ao abrir o app.
  static const String initial = portal;

  static Map<String, WidgetBuilder> get routes => <String, WidgetBuilder>{
    portal: (_) => const PortalPage(),
  };
}
