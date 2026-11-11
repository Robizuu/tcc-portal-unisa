import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'app.dart';

/// Ponto de entrada do aplicativo.
///
/// Mantido o mais enxuto possível: só inicializa o que precisa existir
/// ANTES da primeira tela.
Future<void> main() async {
  // Garante que os canais de comunicação com o código nativo (plugins)
  // estejam prontos antes de qualquer chamada a eles.
  WidgetsFlutterBinding.ensureInitialized();

  // Android: em modo debug, permite inspecionar o WebView pelo Chrome do
  // computador (chrome://inspect). É a ferramenta para investigar erros de
  // carregamento e lentidão do portal. Desligado em release por segurança.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
  }

  // Desliga o log interno do flutter_inappwebview (ativo por padrão em
  // debug). Ele imprime URLs COMPLETAS, com query strings que podem conter
  // tokens de sessão/acesso, contrariando o cuidado do nosso próprio log
  // (ver PortalController._logNavigation) e o RNF01. Também reduz o ruído
  // do console, deixando visíveis só as linhas "[Portal]".
  PlatformInAppWebViewController.debugLoggingSettings.enabled = false;

  // Etapa 9: o app desenha a tela inteira, por trás das barras do sistema.
  // No Android 15+ isso já é obrigatório; aqui ativamos também do 8 ao 14,
  // para o visual (topo azul, barra de abas até a borda) ser igual em todas
  // as versões suportadas (RNF06).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const PortalApp());
}
