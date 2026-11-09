/// Configurações centrais do aplicativo.
///
/// Todos os dados que dependem da instituição (URLs, domínios, canais de
/// suporte) ficam concentrados AQUI. Assim, se o portal mudar de endereço,
/// basta alterar este arquivo; nenhuma tela precisa ser modificada
/// (RNF05 – Manutenibilidade).
///
/// `abstract final class` (Dart 3) impede que a classe seja instanciada ou
/// estendida: ela serve apenas como "namespace" de constantes.
abstract final class AppConfig {
  /// Nome exibido na interface.
  static const String appName = 'Portal UNISA';

  /// Página inicial carregada pelo WebView.
  static const String portalHomeUrl = 'https://portalaluno.unisa.br/inicio';

  /// Domínios que podem ser abertos DENTRO do app (RF08).
  ///
  /// A comparação é feita pelo HOST (domínio), nunca pelo caminho da URL:
  /// cada item vale para o domínio exato e para todos os seus subdomínios.
  /// Qualquer outro endereço será aberto fora do app (navegador/app padrão).
  ///
  /// Por que não filtrar pelo caminho (ex.: só "/Aluno")? Porque sites
  /// redirecionam para outros caminhos (login, erro, arquivos), e o usuário
  /// seria jogado para fora do app no meio de uma tarefa.
  static const List<String> allowedDomains = <String>[
    // Cobre portalaluno.unisa.br, digital.unisa.br, atendimento.unisa.br e
    // qualquer outro subdomínio institucional (ex.: páginas de login).
    'unisa.br',
    // Avaliações (plataforma do Grupo A). Apenas este subdomínio, e não
    // grupoa.com.br inteiro, para não abrir o site comercial dentro do app.
    'avalia.grupoa.com.br',
    // Agendamento com a coordenação (inclui www.).
    'agendamentocoordenacaounisa.com',
  ];

  /// Domínios cujos links devem abrir, de preferência, no APP NATIVO do
  /// serviço, e não no navegador (RF08).
  ///
  /// Zoom: as aulas ao vivo acontecem no Zoom. O app oficial do Zoom tem
  /// todos os recursos (áudio, vídeo, chat, levantar a mão) e é ELE que pede
  /// a permissão do microfone. Assim, o nosso app nunca acessa o microfone
  /// (RNF01/LGPD). Se o app Zoom não estiver instalado, o link abre no
  /// navegador, onde a Zoom oferece a versão web.
  ///
  /// Por que não abrir o Zoom dentro do WebView? A Zoom só suporta
  /// oficialmente navegadores (Chrome, Safari...), não WebViews. Na versão
  /// web móvel há menos recursos, e o professor pode desativar a entrada
  /// pelo navegador.
  static const List<String> nativeAppDomains = <String>['zoom.us', 'zoom.com'];

  /// Página oficial de recuperação de senha (atalho do RF06).
  ///
  /// `null` enquanto a URL não for conhecida: o menu (Etapa 8) simplesmente
  /// esconde esse atalho, em vez de levar o usuário a uma página errada.
  // TODO(tcc): preencher quando a instituição informar a URL.
  static const String? passwordRecoveryUrl = null;

  /// Canal de suporte (RF06): agendamento de atendimento com a coordenação.
  static const String supportUrl =
      'https://www.agendamentocoordenacaounisa.com/';
}
