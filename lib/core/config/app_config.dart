/// Configurações do aplicativo que dependem da instituição.
///
/// Se um endereço do portal mudar, só este arquivo precisa ser alterado.
abstract final class AppConfig {
  /// Nome exibido na interface.
  static const String appName = 'Portal UNISA';

  /// Página carregada ao abrir o app.
  static const String portalHomeUrl = 'https://portalaluno.unisa.br/inicio';

  /// Domínios abertos dentro do app (RF08).
  ///
  /// Cada item vale para o domínio e todos os seus subdomínios. Os demais
  /// endereços abrem fora do app.
  static const List<String> allowedDomains = <String>[
    // Portal, Moodle, atendimento e demais subdomínios da UNISA.
    'unisa.br',
    // Plataforma de avaliações (apenas este subdomínio).
    'avalia.grupoa.com.br',
    // Agendamento com a coordenação.
    'agendamentocoordenacaounisa.com',
  ];

  /// Domínios que abrem preferencialmente no app do próprio serviço (RF08).
  ///
  /// Zoom: as reuniões abrem no app Zoom, que cuida do áudio, do vídeo e da
  /// permissão do microfone. Sem o app instalado, abrem no navegador.
  static const List<String> nativeAppDomains = <String>['zoom.us', 'zoom.com'];

  /// Página de recuperação de senha (RF06).
  ///
  /// Enquanto for `null`, o atalho não aparece no menu.
  // TODO(tcc): preencher quando a instituição informar a URL.
  static const String? passwordRecoveryUrl = null;

  /// Canal de suporte: agendamento de atendimento com a coordenação.
  static const String supportUrl =
      'https://www.agendamentocoordenacaounisa.com/';
}
