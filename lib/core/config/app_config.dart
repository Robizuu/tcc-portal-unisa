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
