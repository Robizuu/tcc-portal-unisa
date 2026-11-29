import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';

/// Consulta o estado da rede do celular (RF03, RF09), via connectivity_plus.
///
/// Informa se há uma rede ligada (Wi-Fi, dados móveis...), e não se ela tem
/// acesso real à internet.
class ConnectivityService {
  const ConnectivityService();

  /// Diz se há alguma rede ligada.
  Future<bool> hasNetwork() async {
    try {
      return _isConnected(await Connectivity().checkConnectivity());
    } on PlatformException {
      // Sem como consultar, considera que há rede.
      return true;
    }
  }

  /// Emite `true`/`false` sempre que a rede liga ou desliga.
  Stream<bool> get onNetworkChanged =>
      Connectivity().onConnectivityChanged.map(_isConnected).distinct();

  static bool _isConnected(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}
