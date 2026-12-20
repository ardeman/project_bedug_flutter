import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/design/glass_controls.dart';
import '../../core/design/liquid_glass.dart';
import '../../core/design/material_controls.dart';
import '../../core/design/platform_capabilities.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/services/prayer_service.dart';
import '../../core/services/prayer_time_adjustments.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/time_format.dart';
import '../../generated/l10n/app_localizations.dart';
import 'settings_section.dart';

/// Moves each calculated time by whole minutes so it can match a local
/// timetable. Offsets apply to the schedule, notifications and widgets.
class PrayerAdjustmentScreen extends ConsumerWidget {
  const PrayerAdjustmentScreen({super.key});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l10n = AppLocalizations.of(ctx);
    final settings = ref.watch(settingsProvider);
    final adjustments = settings.prayerAdjustments;
    final times = ref.watch(prayerProvider).times;
    final notifier = ref.read(settingsProvider.notifier);

    DateTime? timeOf(PrayerTimeSlot slot) => switch (slot) {
      PrayerTimeSlot.fajr => times?.fajr,
      PrayerTimeSlot.sunrise => times?.sunrise,
      PrayerTimeSlot.dhuhr => times?.dhuhr,
      PrayerTimeSlot.asr => times?.asr,
      PrayerTimeSlot.maghrib => times?.maghrib,
      PrayerTimeSlot.isha => times?.isha,
    };

    String nameOf(PrayerTimeSlot slot) => switch (slot) {
      PrayerTimeSlot.fajr => l10n.fajr,
      PrayerTimeSlot.sunrise => l10n.sunrise,
      PrayerTimeSlot.dhuhr => l10n.dhuhr,
      PrayerTimeSlot.asr => l10n.asr,
      PrayerTimeSlot.maghrib => l10n.maghrib,
      PrayerTimeSlot.isha => l10n.isha,
    };

    return Scaffold(
      extendBodyBehindAppBar: PlatformCapabilities.isApple,
      appBar: GlassTopBar(
        title: l10n.prayerAdjustment,
        actions: [
          GlassTopBarAction(
            icon: Icons.restart_alt,
            tooltip: l10n.prayerAdjustmentReset,
            onPressed: adjustments.isZero
                ? null
                : notifier.resetPrayerAdjustments,
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.only(
          top: PlatformCapabilities.isApple
              ? kToolbarHeight + MediaQuery.paddingOf(ctx).top
              : 0,
          bottom: MediaQuery.paddingOf(ctx).bottom + AppSpacing.lg,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.prayerAdjustmentSubtitle,
              style: Theme.of(ctx).textTheme.bodyMedium
                  ?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant),
            ),
          ),
          SettingsSection(
            children: [
              for (final slot in PrayerTimeSlot.values)
                PlatformListTile(
                  title: Text(nameOf(slot)),
                  subtitle: Text(
                    [
                      if (timeOf(slot) case final time?) formatClock(time),
                      switch (adjustments.of(slot)) {
                        0 => l10n.prayerAdjustmentNone,
                        final minutes when minutes > 0 =>
                          l10n.prayerAdjustmentLater(minutes),
                        final minutes => l10n.prayerAdjustmentEarlier(-minutes),
                      },
                    ].join(' · '),
                  ),
                  trailing: _AdjustmentStepper(
                    slot: slot,
                    minutes: adjustments.of(slot),
                    onChanged: (minutes) =>
                        notifier.setPrayerAdjustment(slot, minutes),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The settings-row summary: as calculated, or the times that moved.
String prayerAdjustmentSummary(
  AppLocalizations l10n,
  PrayerTimeAdjustments adjustments,
) {
  if (adjustments.isZero) return l10n.prayerAdjustmentNone;
  String label(int minutes) => minutes > 0
      ? l10n.prayerAdjustmentLater(minutes)
      : l10n.prayerAdjustmentEarlier(-minutes);
  String name(PrayerTimeSlot slot) => switch (slot) {
    PrayerTimeSlot.fajr => l10n.fajr,
    PrayerTimeSlot.sunrise => l10n.sunrise,
    PrayerTimeSlot.dhuhr => l10n.dhuhr,
    PrayerTimeSlot.asr => l10n.asr,
    PrayerTimeSlot.maghrib => l10n.maghrib,
    PrayerTimeSlot.isha => l10n.isha,
  };
  return [
    for (final slot in PrayerTimeSlot.values)
      if (adjustments.of(slot) != 0)
        '${name(slot)} ${label(adjustments.of(slot))}',
  ].join(' · ');
}

class _AdjustmentStepper extends StatelessWidget {
  const _AdjustmentStepper({
    required this.slot,
    required this.minutes,
    required this.onChanged,
  });

  final PrayerTimeSlot slot;
  final int minutes;
  final ValueChanged<int> onChanged;

  /// Wide enough for a signed two-digit offset.
  static const _labelWidth = 36.0;

  @override
  Widget build(BuildContext ctx) {
    final l10n = AppLocalizations.of(ctx);
    final label = switch (minutes) {
      0 => '0',
      > 0 => '+$minutes',
      _ => '−${-minutes}',
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AdjustButton(
          key: ValueKey('prayer-adjust-${slot.name}-earlier'),
          icon: Icons.remove,
          tooltip: l10n.prayerAdjustmentDecrease,
          onPressed: minutes > -PrayerTimeAdjustments.limit
              ? () => onChanged(minutes - 1)
              : null,
        ),
        SizedBox(
          width: _labelWidth,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(ctx).textTheme.labelLarge,
          ),
        ),
        _AdjustButton(
          key: ValueKey('prayer-adjust-${slot.name}-later'),
          icon: Icons.add,
          tooltip: l10n.prayerAdjustmentIncrease,
          onPressed: minutes < PrayerTimeAdjustments.limit
              ? () => onChanged(minutes + 1)
              : null,
        ),
      ],
    );
  }
}

class _AdjustButton extends StatelessWidget {
  const _AdjustButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Smaller than a toolbar button so the stepper fits a settings row.
  static const _size = 32.0;

  @override
  Widget build(BuildContext ctx) {
    if (PlatformCapabilities.isApple) {
      final enabled = onPressed != null;
      return IgnorePointer(
        ignoring: !enabled,
        child: Opacity(
          opacity: enabled ? 1 : 0.38,
          child: GlassIconButton(
            icon: icon,
            onPressed: onPressed ?? () {},
            size: _size,
            color: AppColors.accentOf(ctx),
          ),
        ),
      );
    }
    return MaterialIconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}
