import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/features/portal/widgets/screen_insets.dart';

/// Testes das faixas laterais com o celular deitado (Etapa 9).
void main() {
  // Celular deitado, ~ POCO X6 Pro: 986 x 443 pixels lógicos.
  const tela = Size(986, 443);

  DisplayFeature camera(Rect bounds) => DisplayFeature(
    bounds: bounds,
    type: DisplayFeatureType.cutout,
    state: DisplayFeatureState.unknown,
  );

  group('cutoutDepths', () {
    test('câmera do lado esquerdo', () {
      final d = cutoutDepths(tela, [
        camera(const Rect.fromLTWH(0, 205, 34, 33)),
      ]);
      expect(d.left, 34);
      expect(d.right, 0);
    });

    test('câmera do lado direito (celular girado para o outro lado)', () {
      final d = cutoutDepths(tela, [
        camera(const Rect.fromLTWH(952, 205, 34, 33)),
      ]);
      expect(d.left, 0);
      expect(d.right, 34);
    });

    test('sem câmera informada (ex.: Android 8), nenhuma profundidade', () {
      final d = cutoutDepths(tela, const []);
      expect(d.left, 0);
      expect(d.right, 0);
    });

    test('dobradiças e outros recursos não contam como câmera', () {
      final d = cutoutDepths(tela, [
        const DisplayFeature(
          bounds: Rect.fromLTWH(0, 0, 20, 443),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
      ]);
      expect(d.left, 0);
    });
  });

  group('physicalBottomSide (menu no "embaixo" físico)', () {
    RailSide lado({
      double cameraEsq = 0,
      double cameraDir = 0,
      double espacoEsq = 0,
      double espacoDir = 0,
    }) => physicalBottomSide(
      cutoutLeft: cameraEsq,
      cutoutRight: cameraDir,
      paddingLeft: espacoEsq,
      paddingRight: espacoDir,
    );

    test('câmera à esquerda: menu à direita (lado oposto à câmera)', () {
      expect(lado(cameraEsq: 34, espacoEsq: 34), RailSide.right);
    });

    test('câmera à direita: menu à esquerda', () {
      expect(lado(cameraDir: 34, espacoDir: 34), RailSide.left);
    });

    test('a câmera decide mesmo com os 3 botões do Android no outro lado', () {
      // Câmera à esquerda e botões à direita: ambos indicam a direita.
      expect(lado(cameraEsq: 34, espacoEsq: 34, espacoDir: 48), RailSide.right);
    });

    test('sem câmera informada, segue os 3 botões do Android', () {
      expect(lado(espacoDir: 48), RailSide.right);
      expect(lado(espacoEsq: 48), RailSide.left);
    });

    test('sem nenhuma pista, usa a rotação padrão (direita)', () {
      expect(lado(), RailSide.right);
    });
  });
}
