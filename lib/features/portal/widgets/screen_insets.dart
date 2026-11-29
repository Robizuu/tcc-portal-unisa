/// Posição do menu lateral com o celular deitado.
///
/// O menu fica na borda que é o "embaixo" físico do aparelho (a mesma da
/// barra de 3 botões do Android), do lado oposto à câmera. O lado é deduzido
/// assim:
///
/// - câmera à esquerda: menu à direita;
/// - câmera à direita: menu à esquerda;
/// - sem câmera informada: lado dos botões do Android;
/// - sem nenhuma informação: direita.
library;

import 'dart:ui' show DisplayFeature, DisplayFeatureType, Size;

/// Profundidade, em pixels lógicos, dos recortes de câmera encostados nas
/// bordas esquerda e direita da tela.
///
/// [features] vem de `MediaQuery.displayFeatures` (vazia no Android 8).
({double left, double right}) cutoutDepths(
  Size screen,
  List<DisplayFeature> features,
) {
  var left = 0.0;
  var right = 0.0;
  for (final f in features) {
    if (f.type != DisplayFeatureType.cutout) continue;
    if (f.bounds.left <= 0.5) {
      left = f.bounds.right > left ? f.bounds.right : left;
    }
    if (f.bounds.right >= screen.width - 0.5) {
      final depth = screen.width - f.bounds.left;
      right = depth > right ? depth : right;
    }
  }
  return (left: left, right: right);
}

/// Lado da tela onde fica o menu lateral.
enum RailSide { left, right }

/// Deduz qual lado da tela é o "embaixo" físico do aparelho.
///
/// [paddingLeft]/[paddingRight]: espaço reservado pelo sistema em cada lado.
RailSide physicalBottomSide({
  required double cutoutLeft,
  required double cutoutRight,
  required double paddingLeft,
  required double paddingRight,
}) {
  // A câmera fica no topo físico: o menu vai para o lado oposto.
  if (cutoutLeft > 0 && cutoutRight == 0) return RailSide.right;
  if (cutoutRight > 0 && cutoutLeft == 0) return RailSide.left;

  // A barra de 3 botões do Android fica no "embaixo" físico.
  if (paddingRight > paddingLeft) return RailSide.right;
  if (paddingLeft > paddingRight) return RailSide.left;

  // Rotação padrão do Android.
  return RailSide.right;
}
