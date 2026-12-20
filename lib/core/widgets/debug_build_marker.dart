import 'package:material_ui/material_ui.dart';

import '../../generated/l10n/app_localizations.dart';
import '../constants/app_colors.dart';
import '../services/app_identity.dart';
import '../theme/app_tokens.dart';

/// Height of the debug label row under the status bar. [AppSpacing.lg] fits
/// [TextTheme.labelSmall] without covering the prayer header or app-bar actions.
const _debugStripHeight = AppSpacing.lg;

/// Translucent DEBUG strip for debug builds. It sits above the app and shifts
/// the view down, so it never covers buttons or other actionable controls.
class DebugBuildMarker extends StatelessWidget {
  const DebugBuildMarker({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AppIdentity.showDebugMarker) return child;
    final l10n = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final gold = dark ? AppColors.goldDark : AppColors.gold;
    final topInset = MediaQuery.paddingOf(context).top;
    return Column(
      children: [
        IgnorePointer(
          child: ColoredBox(
            color: gold.withValues(alpha: 0.42),
            child: Padding(
              padding: EdgeInsets.only(top: topInset),
              child: SizedBox(
                height: _debugStripHeight,
                width: double.infinity,
                child: Center(
                  child: Text(
                    l10n.debugBuildBanner,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      color: (dark ? AppColors.darkText : AppColors.lightText)
                          .withValues(alpha: 0.78),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
