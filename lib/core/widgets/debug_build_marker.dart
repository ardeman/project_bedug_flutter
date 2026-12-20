import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../generated/l10n/app_localizations.dart';
import '../constants/app_colors.dart';
import '../services/app_identity.dart';
import '../theme/app_tokens.dart';

/// Height of the debug label row under the status bar. [AppSpacing.lg] fits
/// [TextTheme.labelSmall] without covering the prayer header or app-bar actions.
const _debugStripHeight = AppSpacing.lg;

/// Translucent DEBUG mark for debug and profile builds. The app view is shifted
/// below the status bar, this row, and a gap, then clipped, so the label never
/// covers buttons or other actionable controls. The mark itself ignores pointers.
/// [MediaQuery] size stays the full view: liquid-glass lenses use it as the
/// shader resolution, and a shorter size draws the glass out of place.
class DebugBuildMarker extends StatelessWidget {
  const DebugBuildMarker({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AppIdentity.showDebugMarker) return child;
    final l10n = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final gold = dark ? AppColors.goldDark : AppColors.gold;
    // viewPadding stays correct if a parent already consumed padding.top.
    final media = MediaQuery.of(context);
    final topInset = media.viewPadding.top;
    final reserved = topInset + _debugStripHeight + AppSpacing.sm;
    final textColor = (dark ? AppColors.darkText : AppColors.lightText)
        .withValues(alpha: 0.72);
    // Keep the view size. Liquid-glass lenses read MediaQuery.size as the
    // FlutterView resolution; the tour uses its own box for button placement.
    final childMedia = media.copyWith(
      padding: media.padding.copyWith(top: 0),
      viewPadding: media.viewPadding.copyWith(
        top: math.max(0.0, media.viewPadding.top - media.padding.top),
      ),
    );

    return Stack(
      children: [
        Positioned.fill(
          top: reserved,
          child: ClipRect(
            child: MediaQuery(data: childMedia, child: child),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: reserved,
          child: IgnorePointer(
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Padding(
                padding: EdgeInsets.only(top: topInset, bottom: AppSpacing.sm),
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      child: Text(
                        l10n.debugBuildBanner,
                        style: Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
