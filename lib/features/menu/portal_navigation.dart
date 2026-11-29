import 'package:flutter/material.dart';

import '../../core/config/menu_config.dart';
import '../../core/navigation/portal_shortcut.dart';
import '../../core/theme/app_theme.dart';

/// Barra de navegação inferior, usada com o celular em pé (RF06).
///
/// Recebe a aba ativa e avisa os toques por callbacks.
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
      // Rótulos sempre visíveis.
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

/// Barra de navegação lateral, usada com o celular deitado ou em tablets
/// (RF06).
///
/// Tem os mesmos itens e cores da barra inferior. A altura é dividida
/// igualmente entre os itens; se faltar espaço, eles encolhem.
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

  /// Largura da barra.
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

/// Item da barra lateral: ícone dentro de uma cápsula e rótulo abaixo.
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

    // Cores do tema, com as cores padrão do Material 3 como alternativa.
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

    // O TalkBack lê o item como um único botão, com rótulo e estado.
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: Center(
            // Reduz o item se não houver altura suficiente.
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

/// Trata o toque numa aba: abre o atalho ou, na última aba, o "Mais".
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
