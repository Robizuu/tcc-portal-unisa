import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';

/// Widget raiz: define tema, rotas e configurações globais.
///
/// Fica separado do main.dart para manter cada arquivo com uma única
/// responsabilidade: o main() cuida da inicialização de plataforma (plugins,
/// depuração) e este widget cuida só da configuração visual e das rotas.
class PortalApp extends StatelessWidget {
  const PortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Acompanha o tema claro/escuro do sistema do usuário.
      themeMode: ThemeMode.system,
      // Português do Brasil em todos os textos gerados pelo Flutter
      // (ex.: "Ver licenças", "Fechar", descrições do TalkBack).
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      initialRoute: AppRoutes.initial,
      routes: AppRoutes.routes,
    );
  }
}
