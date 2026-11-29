import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'app.dart';

/// Ponto de entrada do aplicativo.
Future<void> main() async {
  // Prepara a comunicação com o código nativo antes de usar os plugins.
  WidgetsFlutterBinding.ensureInitialized();

  // Permite inspecionar o WebView pelo Chrome (chrome://inspect), apenas em
  // modo debug.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
  }

  // Desliga o log interno do plugin, que imprime URLs completas (com
  // possíveis tokens de sessão).
  PlatformInAppWebViewController.debugLoggingSettings.enabled = false;

  // Desenha o app na tela inteira, por trás das barras do sistema.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const PortalApp());
}
