import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';

import '../constants/app_colors.dart';
import 'desktop_sidebar.dart';
import 'liquid_glass.dart';
import 'platform_capabilities.dart';
import 'platform_design.dart';
import 'sf_symbols.dart';

class AdaptiveNavigationDestination {
  final Object icon;
  final Object? selectedIcon;
  final String label;
  final bool isSearch;

  /// Fill for the System Settings–style icon well on [DesktopSidebar].
  /// Ignored by phone tab bars.
  final Color? badgeColor;

  const AdaptiveNavigationDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.isSearch = false,
    this.badgeColor,
  });
}

/// Scaffold adaptive with API destination-driven, example: iOS26 scaffold.
class AdaptiveScaffold extends StatelessWidget {
  final String title;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AdaptiveNavigationDestination> destinations;
  final Widget child;
  final List<Widget>? appBarActions;
  final Widget? leading;
  final bool showAppBar;
  final GlobalKey? navigationKey;

  const AdaptiveScaffold({
    super.key,
    required this.title,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.child,
    this.appBarActions,
    this.leading,
    this.showAppBar = true,
    this.navigationKey,
  });

  @override
  Widget build(BuildContext ctx) {
    return switch (PlatformDesign.current) {
      DesignSystem.liquidGlass => _buildApple(ctx),
      DesignSystem.fluentDesign => _buildFluent(ctx),
      DesignSystem.materialYou => _buildMaterial(ctx),
    };
  }

  List<DesktopSidebarItem> _sidebarItems(BuildContext ctx) {
    final dark = Theme.of(ctx).brightness == Brightness.dark;
    return [
      for (final d in destinations)
        DesktopSidebarItem(
          icon: _materialIconFor(d.icon),
          activeIcon: _materialIconFor(d.selectedIcon ?? d.icon),
          label: d.label,
          badgeColor:
              d.badgeColor ??
              (dark ? AppColors.sidebarNeutralDark : AppColors.sidebarNeutral),
        ),
    ];
  }

  Widget _buildApple(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    final mq = MediaQuery.of(ctx);
    final navItems = destinations
        .map(
          (d) => GlassNavItem(
            icon: _materialIconFor(d.icon),
            activeIcon: _materialIconFor(d.selectedIcon ?? d.icon),
            label: d.label,
          ),
        )
        .toList(growable: false);

    final bg = isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);

    // macOS: System Settings–style sidebar, not a phone tab bar.
    if (PlatformCapabilities.isMacOS) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        extendBody: true,
        backgroundColor: bg,
        appBar: showAppBar ? GlassTopBar(title: title) : null,
        body: GlassNavBackdropScope(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DesktopSidebar(
                key: navigationKey,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                items: _sidebarItems(ctx),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      backgroundColor: bg,
      // Tabs bring their own glass top bar; [appBarActions] and [leading]
      // are Material-only.
      appBar: showAppBar ? GlassTopBar(title: title) : null,
      // The glass bar floats over the page so content refracts through it.
      // The page reports its hero, so the bar's tabs turn light over it.
      body: GlassNavBackdropScope(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Lists end clear of the floating bar.
            MediaQuery(
              data: mq.copyWith(
                padding: mq.padding.copyWith(
                  bottom: GlassNavBar.occupiedHeight(ctx),
                ),
              ),
              child: child,
            ),
            GlassNavBar(
              key: navigationKey,
              currentIndex: selectedIndex,
              onTap: onDestinationSelected,
              items: navItems,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterial(BuildContext ctx) {
    if (PlatformCapabilities.isDesktop) {
      return Scaffold(
        appBar: showAppBar
            ? AppBar(
                title: Text(title),
                actions: appBarActions,
                leading: leading,
              )
            : null,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DesktopSidebar(
              key: navigationKey,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              items: _sidebarItems(ctx),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: showAppBar
          ? AppBar(title: Text(title), actions: appBarActions, leading: leading)
          : null,
      body: child,
      bottomNavigationBar: PlatformDesign.usesExpressive
          ? M3ENavigationBar(
              key: navigationKey,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              // Side-by-side icon and label items need room for the longest
              // label (such as "Waktu Salat") and its padding; the package's
              // fixed 600 breakpoint overflows with four tabs. Larger text
              // needs proportionally more room.
              wideBreakpoint:
                  destinations.length *
                  MediaQuery.textScalerOf(ctx).scale(_wideDestinationWidth),
              destinations: [
                for (final d in destinations)
                  M3ENavigationBarDestination(
                    icon: Icon(_materialIconFor(d.icon)),
                    selectedIcon: Icon(
                      _materialIconFor(d.selectedIcon ?? d.icon),
                    ),
                    label: d.label,
                  ),
              ],
            )
          : NavigationBar(
              key: navigationKey,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: destinations
                  .map(
                    (d) => NavigationDestination(
                      icon: Icon(_materialIconFor(d.icon)),
                      selectedIcon: Icon(
                        _materialIconFor(d.selectedIcon ?? d.icon),
                      ),
                      label: d.label,
                    ),
                  )
                  .toList(growable: false),
            ),
    );
  }

  Widget _buildFluent(BuildContext ctx) {
    final scheme = Theme.of(ctx).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(ctx).scaffoldBackgroundColor,
      appBar: showAppBar
          ? AppBar(
              title: Text(
                title,
                style: Theme.of(ctx).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              elevation: 0,
              backgroundColor: scheme.surface,
              actions: appBarActions,
              leading: leading,
            )
          : null,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DesktopSidebar(
            key: navigationKey,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            items: _sidebarItems(ctx),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  /// Room each horizontal Expressive nav item needs: its icon, label and
  /// indicator padding.
  static const _wideDestinationWidth = 220.0;

  IconData _materialIconFor(Object icon) {
    if (icon is IconData) return icon;
    if (icon is String) {
      return SFSymbols.materialFallback(icon);
    }
    return Icons.circle;
  }
}
