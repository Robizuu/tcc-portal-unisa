import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/navigation/link_policy.dart';

/// Abre links FORA do app (RF08), usando o pacote url_launcher.
///
/// Fica numa classe separada (camada de "serviço") para que:
/// - a tela e o controller não dependam diretamente do url_launcher;
/// - os testes possam trocar esta classe por uma versão falsa, que só
///   registra o que seria aberto (ver test/portal_controller_test.dart).
class LinkLauncherService {
  const LinkLauncherService();

  /// Abre [uri] fora do app. Retorna `false` se nenhum app conseguiu abrir.
  ///
  /// Ordem de tentativa:
  /// 1. para domínios com app próprio (ex.: Zoom), o APP NATIVO, sem
  ///    passar pelo navegador. Isso evita a página intermediária "Abrir no
  ///    app Zoom?" e já cai direto na reunião;
  /// 2. o aplicativo padrão do Android para o endereço (geralmente o
  ///    navegador; para tel: e mailto:, o discador e o app de e-mail).
  Future<bool> openOutsideApp(Uri uri) async {
    if (prefersNativeApp(uri) &&
        await _tryLaunch(uri, LaunchMode.externalNonBrowserApplication)) {
      return true;
    }
    return _tryLaunch(uri, LaunchMode.externalApplication);
  }

  Future<bool> _tryLaunch(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode);
    } on PlatformException {
      // Nenhum app instalado sabe abrir este endereço neste modo.
      return false;
    }
  }
}
