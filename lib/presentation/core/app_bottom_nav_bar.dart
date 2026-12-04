import 'package:material_ui/material_ui.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';

/// Bottom navigation for the four main tabs (Home, Files, Tools, Me).
///
/// Built by hand (not Material's NavigationBar) to match the design exactly:
/// 76 high, 1px top line, a 56x30 pill behind the selected icon, and the same
/// outline icon for selected and unselected tabs.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentIndex, required this.onSelected});

  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const _items = <_NavItem>[
    _NavItem(Icons.home_outlined, AppStrings.tabHome),
    _NavItem(Icons.folder_outlined, AppStrings.tabFiles),
    _NavItem(Icons.grid_view_outlined, AppStrings.tabTools),
    _NavItem(Icons.settings_outlined, AppStrings.tabSettings),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: context.colors.surface,
      child: Container(
        height: 76 + bottomInset,
        padding: EdgeInsets.only(bottom: bottomInset),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: context.lineColor))),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: _NavTab(item: _items[i], selected: i == currentIndex, onTap: () => onSelected(i)),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _NavTab extends StatelessWidget {
  const _NavTab({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? scheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(item.icon, size: 24, color: selected ? context.primaryText : context.secondaryText),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                height: 1.2,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? scheme.onSurface : context.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
