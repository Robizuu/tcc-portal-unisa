import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';

/// Consulta o estado da rede do celular (RF03, RF09), via connectivity_plus.
///
/// Limitação importante: o pacote informa se o Wi-Fi ou os dados móveis
/// estão LIGADOS, e não se há acesso real à internet. Um Wi-Fi de hotel
/// sem login aparece como "conectado". Por isso este serviço nunca decide
/// sozinho se há erro: ele só complementa o erro informado pelo WebView
/// (ver features/error/error_kind.dart).
///
/// Fica numa classe própria para que os testes usem uma versão falsa.
class ConnectivityService {
  const ConnectivityService();

  /// Se há alguma rede ligada (Wi-Fi, dados móveis, cabo, VPN...).
  Future<bool> hasNetwork() async {
    try {
      return _isConnected(await Connectivity().checkConnectivity());
    } on PlatformException {
      // Se não der para consultar, assume que há rede: o pior caso é
      // mostrar "falha de conexão" em vez de "sem internet".
      return true;
    }
  }

  /// Emite `true`/`false` sempre que a rede liga ou desliga.
  Stream<bool> get onNetworkChanged =>
      Connectivity().onConnectivityChanged.map(_isConnected).distinct();

  static bool _isConnected(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}
