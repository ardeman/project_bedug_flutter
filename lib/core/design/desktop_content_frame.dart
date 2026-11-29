import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'platform_capabilities.dart';

/// Caps [child] at a readable max width and, on desktop, adds horizontal
/// padding. On a phone narrower than [maxContentWidth] the cap is a no-op.
class DesktopContentFrame extends StatelessWidget {
  /// Default max width for list-heavy screens (Settings, Worship, Quran).
  static const double maxWidth = 800;

  /// Slightly narrower for the prayer schedule list under a full-bleed hero.
  static const double prayerListMaxWidth = 720;

  final Widget child;
  final double maxContentWidth;

  const DesktopContentFrame({
    super.key,
    required this.child,
    this.maxContentWidth = maxWidth,
  });

  /// Prayer-times schedule column under the hero.
  const DesktopContentFrame.prayerList({super.key, required this.child})
    : maxContentWidth = prayerListMaxWidth;

  @override
  Widget build(BuildContext context) {
    final content = PlatformCapabilities.isDesktop
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: child,
          )
        : child;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: content,
      ),
    );
  }
}
