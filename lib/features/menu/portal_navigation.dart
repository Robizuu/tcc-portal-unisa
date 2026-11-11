import 'package:flutter/material.dart';

import '../../core/config/menu_config.dart';
import '../../core/navigation/portal_shortcut.dart';

/// Barra de navegação INFERIOR (celular em pé), padrão Material Design 3 (RF06).
///
/// Complementa o menu lateral do próprio portal (o "☰"), sem duplicá-lo:
/// traz só as áreas mais usadas, a um toque, sempre visíveis.
///
/// O widget não sabe nada de WebView: recebe a aba ativa e avisa os toques
/// por callbacks. Assim pode ser testado isoladamente.
class PortalNavigationBar extends StatelessWidget {
  const PortalNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onShortcut,
    required this.onMore,
  });

  final int selectedIndex;
  final ValueChanged<PortalShortcut> onShortcut;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      // Rótulos sempre visíveis: ícones sozinhos são ambíguos
      // (heurística nº 6, "reconhecer em vez de lembrar").
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (i) => _select(i, onShortcut, onMore),
      destinations: [
        for (final s in MenuConfig.primary)
          NavigationDestination(
            icon: Icon(s.icon),
            selectedIcon: Icon(s.selectedIcon),
            label: s.label,
          ),
        const NavigationDestination(
          icon: Icon(Icons.more_horiz),
          label: 'Mais',
        ),
      ],
    );
  }
}

/// Barra de navegação LATERAL (celular deitado, tablet), padrão Material
/// Design 3 (RF06). Mesmos destinos da barra inferior; não rouba altura do
/// conteúdo, que é o recurso escasso com o celular na horizontal.
class PortalNavigationRail extends StatelessWidget {
  const PortalNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onShortcut,
    required this.onMore,
  });

  final int selectedIndex;
  final ValueChanged<PortalShortcut> onShortcut;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    // Com o celular deitado, a altura útil é pequena; com a fonte grande da
    // acessibilidade, os rótulos crescem. Se os 5 itens não couberem, a
    // barra ROLA, em vez de estourar ("bottom overflowed", bug encontrado ao
    // girar o celular). Quando cabem, ocupa a altura toda, como antes.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              selectedIndex: selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => _select(i, onShortcut, onMore),
              destinations: [
                for (final s in MenuConfig.primary)
                  NavigationRailDestination(
                    icon: Icon(s.icon),
                    selectedIcon: Icon(s.selectedIcon),
                    label: Text(s.label),
                  ),
                const NavigationRailDestination(
                  icon: Icon(Icons.more_horiz),
                  label: Text('Mais'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Toque numa aba: atalho principal ou "Mais" (sempre a última).
///
/// Tocar na aba que já está ativa abre de novo a página inicial daquela
/// seção, que é o comportamento padrão dos apps Android.
void _select(
  int index,
  ValueChanged<PortalShortcut> onShortcut,
  VoidCallback onMore,
) {
  if (index < MenuConfig.primary.length) {
    onShortcut(MenuConfig.primary[index]);
  } else {
    onMore();
  }
}
