import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/core/theme/app_theme.dart';

/// Testes do tema e das barras do sistema (Etapa 9).
///
/// Garantem que as cores aprovadas não mudem sem querer, por exemplo numa
/// atualização do Flutter que altere o cálculo da paleta.
void main() {
  group('paleta (variante fidelity a partir de #105194)', () {
    test('modo claro usa as cores aprovadas', () {
      final c = AppTheme.light.colorScheme;
      expect(c.brightness, Brightness.light);
      expect(c.primary, const Color(0xFF003A70));
      expect(c.primaryContainer, AppTheme.brandBlue);
      expect(c.surface, const Color(0xFFF9F9FF));
      expect(c.surfaceContainer, const Color(0xFFEDEDF4));
      expect(c.secondaryContainer, const Color(0xFFCCDEFF));
    });

    test('modo escuro usa as cores aprovadas', () {
      final c = AppTheme.dark.colorScheme;
      expect(c.brightness, Brightness.dark);
      expect(c.primary, const Color(0xFFA6C8FF));
      expect(c.surface, const Color(0xFF111318));
      expect(c.surfaceContainer, const Color(0xFF1D2024));
      expect(c.secondaryContainer, const Color(0xFF364762));
    });

    test('a barra lateral tem a mesma cor da barra de abas', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(
          theme.navigationRailTheme.backgroundColor,
          theme.navigationBarTheme.backgroundColor,
        );
      }
    });
  });

  group('menu (barra de abas)', () {
    test('azul no claro e escuro no escuro', () {
      expect(AppTheme.navigationColor(AppTheme.light), AppTheme.brandBlue);
      expect(AppTheme.navigationColor(AppTheme.dark), const Color(0xFF1D2024));
    });

    /// Razão de contraste da WCAG 2.x: (L1 + 0,05) / (L2 + 0,05).
    double contraste(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      final (claro, escuro) = la > lb ? (la, lb) : (lb, la);
      return (claro + 0.05) / (escuro + 0.05);
    }

    test('no azul, textos e ícones atendem ao contraste mínimo (4,5:1)', () {
      const azul = AppTheme.brandBlue;
      final inativo = AppTheme.light.colorScheme.onPrimaryContainer;

      expect(contraste(Colors.white, azul), greaterThanOrEqualTo(4.5));
      expect(contraste(inativo, azul), greaterThanOrEqualTo(4.5));
      // Ícone da aba ativa: azul sobre a cápsula branca.
      expect(contraste(azul, Colors.white), greaterThanOrEqualTo(4.5));
    });

    test('a barra não tem sombra nem tingimento (cor exata)', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(theme.navigationBarTheme.elevation, 0);
        expect(theme.navigationBarTheme.surfaceTintColor, Colors.transparent);
      }
    });
  });

  group('barras do sistema', () {
    test('topo na mesma cor do rodapé (moldura contínua)', () {
      expect(AppTheme.statusBarColor(AppTheme.light), AppTheme.brandBlue);
      expect(AppTheme.statusBarColor(AppTheme.dark), const Color(0xFF1D2024));
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(AppTheme.statusBarColor(theme), AppTheme.navigationColor(theme));
      }
    });

    test('ícones do topo sempre claros (fundo azul ou escuro)', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(
          AppTheme.systemUiStyle(theme).statusBarIconBrightness,
          Brightness.light,
        );
      }
    });

    test('botões ◀ ● ■ claros sobre o rodapé azul ou escuro', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(
          AppTheme.systemUiStyle(theme).systemNavigationBarIconBrightness,
          Brightness.light,
        );
      }
    });

    test('sem a película sobre a navegação de 3 botões', () {
      final SystemUiOverlayStyle style = AppTheme.systemUiStyle(AppTheme.light);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarColor, Colors.transparent);
    });
  });
}
