import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tema visual do aplicativo (Material Design 3), nos modos claro e escuro.
abstract final class AppTheme {
  /// Azul institucional do portal.
  static const Color brandBlue = Color(0xFF105194);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// Monta o tema: a paleta é gerada a partir de [brandBlue] (variante
  /// `fidelity`, que preserva o tom original da cor).
  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: brandBlue,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    final isLight = brightness == Brightness.light;
    final background = isLight ? brandBlue : colorScheme.surfaceContainer;

    // Modo escuro: cores padrão do Material 3, com o fundo do menu definido.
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

    // Modo claro: menu azul, com o item ativo em branco e os inativos em
    // azul-claro (#A1C5FF).
    final label = base.textTheme.labelMedium!;
    final inactive = colorScheme.onPrimaryContainer; // #A1C5FF

    return base.copyWith(
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        // Sem sombra nem tingimento, para a cor ficar exatamente igual à da
        // área dos botões do Android.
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
      // Barra lateral (celular deitado) com as mesmas cores da inferior.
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

  /// Cor do menu e das faixas do sistema: azul no claro, cinza-escuro no
  /// escuro.
  static Color navigationColor(ThemeData theme) =>
      theme.navigationBarTheme.backgroundColor ??
      theme.colorScheme.surfaceContainer;

  /// Cor de textos e ícones sobre [navigationColor].
  static Color onNavigationColor(ThemeData theme) =>
      theme.brightness == Brightness.light
      ? Colors.white
      : theme.colorScheme.primary;

  /// Cor da faixa atrás da barra de status (horário, bateria): a mesma do
  /// menu.
  static Color statusBarColor(ThemeData theme) => navigationColor(theme);

  /// Aparência das barras do sistema Android (status e navegação).
  ///
  /// As barras ficam transparentes; a cor visível é a que o app desenha por
  /// baixo delas.
  static SystemUiOverlayStyle systemUiStyle(ThemeData theme) {
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // Ícones claros (o fundo é azul ou escuro).
      statusBarIconBrightness: Brightness.light,
      // Equivalente no iOS.
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      // Botões de navegação do Android claros.
      systemNavigationBarIconBrightness: Brightness.light,
      // Remove a película semitransparente sobre a navegação de 3 botões.
      systemNavigationBarContrastEnforced: false,
    );
  }
}
