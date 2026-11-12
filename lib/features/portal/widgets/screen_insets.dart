/// Posição do menu com o celular DEITADO (Etapa 9).
///
/// Regra: o menu fica sempre na borda que é o "embaixo" FÍSICO do aparelho
/// (a borda onde ele fica com o celular em pé). É a mesma regra que o
/// Android usa para a barra de 3 botões do sistema nos celulares: deitando
/// para um lado ela vai para a direita; para o outro, para a esquerda.
///
/// Assim, o menu do app fica colado aos botões do sistema (um único
/// "rodapé"), no mesmo lugar para o polegar, e do lado oposto à câmera.
///
/// O Flutter não informa diretamente para que lado o aparelho girou; a
/// rotação é deduzida do que ele informa (testado em
/// test/screen_insets_test.dart):
///
/// | Pista disponível                       | "Embaixo" físico          |
/// |----------------------------------------|---------------------------|
/// | câmera à esquerda (topo físico)        | direita                   |
/// | câmera à direita                       | esquerda                  |
/// | sem câmera; botões do sistema num lado | o lado dos botões         |
/// | nenhuma pista (ex.: Android 8, gestos) | direita (rotação padrão)  |
library;

import 'dart:ui' show DisplayFeature, DisplayFeatureType, Size;

/// Profundidade (em pixels lógicos) das câmeras/sensores encostados nas
/// bordas esquerda e direita da tela.
///
/// O Android informa o retângulo exato de cada recorte de câmera; o
/// Flutter o repassa em `MediaQuery.displayFeatures` (Android 9+; no
/// Android 8 a lista vem vazia).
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

/// Lado da tela onde fica o menu com o celular deitado.
enum RailSide { left, right }

/// Deduz qual lado da tela é o "embaixo" físico do aparelho.
///
/// [paddingLeft]/[paddingRight]: espaço que o sistema reserva em cada lado
/// (câmera ou barra de 3 botões).
RailSide physicalBottomSide({
  required double cutoutLeft,
  required double cutoutRight,
  required double paddingLeft,
  required double paddingRight,
}) {
  // A câmera frontal fica no topo físico: o "embaixo" é o lado oposto.
  if (cutoutLeft > 0 && cutoutRight == 0) return RailSide.right;
  if (cutoutRight > 0 && cutoutLeft == 0) return RailSide.left;

  // Sem câmera informada: nos celulares, a barra de 3 botões do Android
  // fica justamente no "embaixo" físico.
  if (paddingRight > paddingLeft) return RailSide.right;
  if (paddingLeft > paddingRight) return RailSide.left;

  // Sem pistas: a rotação "paisagem" padrão do Android (90°) põe o
  // "embaixo" físico à direita.
  return RailSide.right;
}
