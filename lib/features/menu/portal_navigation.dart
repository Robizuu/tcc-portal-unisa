import 'package:flutter/material.dart';

import '../../core/config/menu_config.dart';
import '../../core/navigation/portal_shortcut.dart';
import '../../core/theme/app_theme.dart';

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

/// Barra de navegação LATERAL (celular deitado, tablet) (RF06).
///
/// Mesmos destinos e cores da barra inferior; não rouba altura do conteúdo,
/// que é o recurso escasso com o celular na horizontal. Fica sempre no
/// "embaixo" físico do aparelho (ver screen_insets.dart).
///
/// Por que não o `NavigationRail` pronto do Flutter: nele cada item tem
/// altura fixa; com o celular deitado os 5 itens não cabiam ("bottom
/// overflowed") e, com rolagem, ficavam deslocados e roláveis (achados nos
/// testes no POCO X6 Pro). Aqui a altura é DIVIDIDA igualmente entre os
/// itens: ficam sempre distribuídos e centralizados, sem rolagem; se faltar
/// espaço (fonte grande), encolhem em vez de estourar.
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

  /// Largura da barra (a mesma do NavigationRail do Material 3).
  static const double width = 80;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final s in MenuConfig.primary) (s.label, s.icon, s.selectedIcon),
      ('Mais', Icons.more_horiz, Icons.more_horiz),
    ];

    return Material(
      color: AppTheme.navigationColor(Theme.of(context)),
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _RailItem(
                  label: items[i].$1,
                  icon: items[i].$2,
                  selectedIcon: items[i].$3,
                  selected: i == selectedIndex,
                  onTap: () => _select(i, onShortcut, onMore),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Um item da barra lateral: cápsula com o ícone + rótulo, nas cores do
/// tema (as mesmas da barra inferior).
class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rail = theme.navigationRailTheme;
    final scheme = theme.colorScheme;
    final label = theme.textTheme.labelMedium!;

    // Cores do tema; no modo escuro (sem cores próprias) usa as padrão do
    // Material 3 para a navegação.
    final indicator = rail.indicatorColor ?? scheme.secondaryContainer;
    final iconColor = selected
        ? rail.selectedIconTheme?.color ?? scheme.onSecondaryContainer
        : rail.unselectedIconTheme?.color ?? scheme.onSurfaceVariant;
    final textStyle = selected
        ? rail.selectedLabelTextStyle ??
              label.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              )
        : rail.unselectedLabelTextStyle ??
              label.copyWith(color: scheme.onSurfaceVariant);

    // MergeSemantics: o TalkBack lê o item como UMA coisa só ("Notas, botão,
    // selecionado, toque duas vezes para ativar"), juntando o rótulo, o
    // estado e a ação de toque, como numa barra de navegação nativa.
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: Center(
            // scaleDown: se faltar altura (fonte grande), o item encolhe
            // em vez de estourar; com espaço sobrando, fica no tamanho normal.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 56,
                    height: 32,
                    decoration: BoxDecoration(
                      color: selected ? indicator : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      selected ? selectedIcon : icon,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(this.label, style: textStyle),
                ],
              ),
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
