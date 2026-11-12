import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tema visual do aplicativo, seguindo o Material Design 3 (RNF04).
///
/// O app acompanha o modo claro/escuro do celular. O conteúdo das páginas
/// segue o próprio site: o Moodle tem tema escuro; a página inicial do
/// portal, não.
abstract final class AppTheme {
  /// Azul institucional do portal, extraído da folha de estilos pública da
  /// página de login (portalaluno.unisa.br/css/login.css), onde é a cor
  /// mais usada (cabeçalho, links e títulos).
  static const Color brandBlue = Color(0xFF105194);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// O Material 3 gera a paleta inteira (botões, fundos, barra de abas,
  /// cores de erro) a partir de UMA cor, garantindo contraste adequado
  /// entre texto e fundo nos dois modos.
  ///
  /// Variante `fidelity`: mantém o azul fiel ao portal. A variante padrão
  /// (`tonalSpot`) "diluiria" o azul para #3D5F90, um tom acinzentado que
  /// destoaria do site e faria o app parecer um produto à parte.
  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: brandBlue,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    final isLight = brightness == Brightness.light;
    final background = isLight ? brandBlue : colorScheme.surfaceContainer;

    // Modo escuro: cores padrão do Material 3, só com o fundo fixado.
    if (!isLight) {
      return base.copyWith(
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        navigationRailTheme: NavigationRailThemeData(
          backgroundColor: background,
        ),
      );
    }

    // Modo claro: menu AZUL, continuando a identidade do cabeçalho do portal.
    // Contrastes sobre o azul #105194 (mínimo WCAG para texto: 4,5:1):
    // - item ativo: ícone azul sobre a cápsula branca e rótulo branco, 8,0:1;
    // - itens inativos: azul-claro #A1C5FF, 4,5:1 (mais discretos, mas
    //   legíveis). Os valores são verificados em test/app_theme_test.dart.
    final label = base.textTheme.labelMedium!;
    final inactive = colorScheme.onPrimaryContainer; // #A1C5FF

    return base.copyWith(
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        // Sem "tingimento" nem sombra: a cor tem de ser EXATAMENTE a mesma
        // da faixa dos botões do Android, logo abaixo.
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Colors.white,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? brandBlue : inactive,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? label.copyWith(color: Colors.white, fontWeight: FontWeight.w600)
              : label.copyWith(color: inactive),
        ),
      ),
      // A barra lateral (celular deitado) segue o mesmo padrão da inferior,
      // para as duas formas do menu parecerem a mesma peça.
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: background,
        indicatorColor: Colors.white,
        selectedIconTheme: const IconThemeData(color: brandBlue),
        unselectedIconTheme: IconThemeData(color: inactive),
        selectedLabelTextStyle: label.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: label.copyWith(color: inactive),
      ),
    );
  }

  /// Cor do "rodapé": barra de abas, barra lateral, faixa de ajuda do login
  /// e a área dos botões do Android. Azul no claro, escura no escuro.
  static Color navigationColor(ThemeData theme) =>
      theme.navigationBarTheme.backgroundColor ??
      theme.colorScheme.surfaceContainer;

  /// Cor de textos e ícones sobre [navigationColor].
  static Color onNavigationColor(ThemeData theme) =>
      theme.brightness == Brightness.light
      ? Colors.white
      : theme.colorScheme.primary;

  /// Cor da faixa atrás da barra de status (horário, bateria).
  ///
  /// É a MESMA cor do rodapé (menu e botões do Android), formando uma
  /// moldura contínua em volta do portal nos dois modos:
  /// - Claro: o azul, que também continua o cabeçalho do portal.
  /// - Escuro: o cinza-escuro do menu (#1D2024); um topo azul destoaria do
  ///   Moodle escuro. (Antes usava o fundo #111318, que destoava do rodapé
  ///   nos testes no POCO X6 Pro.)
  static Color statusBarColor(ThemeData theme) => navigationColor(theme);

  /// Aparência das barras do sistema Android (topo e navegação).
  ///
  /// A partir do Android 15 o app desenha a tela inteira ("edge-to-edge") e
  /// as barras do sistema ficam transparentes; a cor visível é a do que o
  /// app desenha por baixo delas (ver PortalPage).
  static SystemUiOverlayStyle systemUiStyle(ThemeData theme) {
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // Fundo azul (claro) ou escuro (escuro): ícones claros nos dois casos.
      statusBarIconBrightness: Brightness.light,
      // Equivalente no iOS (lá a propriedade indica o fundo, não os ícones).
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      // Botões ◀ ● ■ claros: o rodapé é azul (claro) ou escuro (escuro).
      systemNavigationBarIconBrightness: Brightness.light,
      // Desliga a película semitransparente que o Android aplica sobre a
      // navegação de 3 botões. Era ela que deixava a barra do sistema com
      // uma cor diferente da barra de abas.
      systemNavigationBarContrastEnforced: false,
    );
  }
}
