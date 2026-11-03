import 'package:flutter/material.dart';

/// Tema visual do aplicativo, seguindo o Material Design 3 (RNF04).
///
/// Nesta etapa o tema é propositalmente mínimo. Na Etapa 9 ele será
/// refinado (cores institucionais, tipografia, ícone e splash).
abstract final class AppTheme {
  /// Cor-semente: o Material 3 gera a paleta inteira (primária,
  /// secundária, superfícies, cores de erro...) a partir de UMA cor,
  /// garantindo contraste adequado entre texto e fundo.
  // TODO(tcc): ajustar para a cor institucional oficial na Etapa 9.
  static const Color _seedColor = Color(0xFF0D47A1);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      );
}
