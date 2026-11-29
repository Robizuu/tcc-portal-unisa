import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/navigation/link_policy.dart';

/// Abre links fora do app (RF08), usando o pacote url_launcher.
class LinkLauncherService {
  const LinkLauncherService();

  /// Abre [uri] fora do app. Retorna `false` se nenhum app conseguiu abrir.
  ///
  /// Tenta primeiro o app do serviço (ex.: Zoom), quando houver; depois, o
  /// app padrão do Android para o endereço (navegador, discador, e-mail).
  Future<bool> openOutsideApp(Uri uri) async {
    if (prefersNativeApp(uri) &&
        await _tryLaunch(uri, LaunchMode.externalNonBrowserApplication)) {
      return true;
    }
    return _tryLaunch(uri, LaunchMode.externalApplication);
  }

  /// Tenta abrir [uri] no modo indicado; `false` se nenhum app aceitar.
  Future<bool> _tryLaunch(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode);
    } on PlatformException {
      return false;
    }
  }
}
