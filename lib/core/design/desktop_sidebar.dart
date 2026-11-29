import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../theme/app_tokens.dart';
import 'glass_controls.dart';
import 'platform_capabilities.dart';
import 'platform_design.dart';

/// One row in a [DesktopSidebar].
class DesktopSidebarItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// Fill for the rounded Settings-style icon well.
  final Color badgeColor;

  const DesktopSidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.badgeColor,
  });
}

/// Finder / System Settings–style source list for desktop shells: a fixed
/// width column with colored icon wells, labels and an accent selection pill.
class DesktopSidebar extends StatelessWidget {
  /// Near System Settings' sidebar share at a typical ~900pt window (~250pt).
  static const double width = 250;

  /// Clears the traffic-light row that [MainFlutterWindow] centers on
  /// [kToolbarHeight], then a small Settings-like gap before the first item.
  static const double _macOSTopClearance = kToolbarHeight + AppSpacing.xs;

  /// Glyph inside the colored well — fills a Settings-sized well.
  static const double _glyphSize = 17;

  /// Outer size of the colored icon well (System Settings General ≈ 30pt).
  static const double _wellSize = 28;

  /// Well corner radius — Settings wells are modestly rounded, not soft cards.
  static const double _wellRadius = 6;

  /// Selection corner radius closer to AppKit source lists than card radii.
  static const double _rowRadius = 6;

  /// Inset of the source list from the sidebar edge (~System Settings 10–12pt).
  static const double _listInset = 10;

  /// Padding inside the selection pill to the icon well (Settings ≈ 9pt).
  static const double _rowHorizontalPadding = 8;

  /// Fixed row height matching System Settings' measured selection (~47pt).
  static const double _rowHeight = 48;

  /// Gap between the colored well and the label.
  static const double _iconLabelGap = 8;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<DesktopSidebarItem> items;

  const DesktopSidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext ctx) {
    final theme = Theme.of(ctx);
    final isApple = PlatformDesign.isApple;
    // Use the toolbar-row height for vertical clearance — not
    // [windowControlsInset], which is the lights' horizontal span.
    final topInset = PlatformCapabilities.isMacOS
        ? MediaQuery.paddingOf(ctx).top + _macOSTopClearance
        : MediaQuery.paddingOf(ctx).top + AppSpacing.sm;

    final list = Padding(
      padding: EdgeInsets.fromLTRB(
        _listInset,
        topInset,
        _listInset,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in items.indexed)
            _SidebarRow(
              item: item,
              selected: i == selectedIndex,
              onTap: () => onDestinationSelected(i),
              apple: isApple,
            ),
        ],
      ),
    );

    // System Settings sidebar grey (light) / elevated dark surface.
    final bg = isApple
        ? (theme.brightness == Brightness.dark
              ? const Color(0xFF1C1C1E)
              : const Color(0xFFE8E8ED))
        : theme.colorScheme.surfaceContainerLow;

    final edge = Container(
      width: 1 / MediaQuery.devicePixelRatioOf(ctx),
      color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
    );

    return SizedBox(
      width: width,
      child: ColoredBox(
        color: bg,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: list),
            edge,
          ],
        ),
      ),
    );
  }
}

class _SidebarRow extends StatelessWidget {
  final DesktopSidebarItem item;
  final bool selected;
  final VoidCallback onTap;
  final bool apple;

  const _SidebarRow({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.apple,
  });

  @override
  Widget build(BuildContext ctx) {
    final theme = Theme.of(ctx);
    final accent = AppColors.accentOf(ctx);
    final radius = BorderRadius.circular(DesktopSidebar._rowRadius);
    // Focused System Settings: accent pill + white label. Finder uses a soft
    // grey pill; we follow Settings because the colored wells need the accent.
    final Color fg;
    final Color fill;
    if (apple) {
      fg = selected ? Colors.white : theme.colorScheme.onSurface;
      fill = selected ? accent : Colors.transparent;
    } else {
      fg = selected
          ? theme.colorScheme.onSecondaryContainer
          : theme.colorScheme.onSurface.withValues(alpha: 0.85);
      fill = selected
          ? theme.colorScheme.secondaryContainer
          : Colors.transparent;
    }

    // Wells stay colored on the accent pill, same as Settings' category icons.
    final well = DecoratedBox(
      decoration: BoxDecoration(
        color: item.badgeColor,
        borderRadius: BorderRadius.circular(DesktopSidebar._wellRadius),
      ),
      child: SizedBox(
        width: DesktopSidebar._wellSize,
        height: DesktopSidebar._wellSize,
        child: Center(
          child: Icon(
            selected ? item.activeIcon : item.icon,
            size: DesktopSidebar._glyphSize,
            color: Colors.white,
          ),
        ),
      ),
    );

    // Fixed height keeps every menu row on the same Settings-like pitch;
    // horizontal inset alone places the well inside the selection pill.
    final row = SizedBox(
      height: DesktopSidebar._rowHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DesktopSidebar._rowHorizontalPadding,
        ),
        child: Row(
          children: [
            well,
            const SizedBox(width: DesktopSidebar._iconLabelGap),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final painted = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      decoration: BoxDecoration(color: fill, borderRadius: radius),
      child: row,
    );

    if (apple) {
      return GlassPressable(
        borderRadius: radius,
        onTap: onTap,
        child: Semantics(
          button: true,
          selected: selected,
          label: item.label,
          child: painted,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Semantics(
          button: true,
          selected: selected,
          label: item.label,
          child: painted,
        ),
      ),
    );
  }
}
