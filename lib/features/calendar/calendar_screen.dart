import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/design/desktop_content_frame.dart';
import '../../core/design/glass_controls.dart';
import '../../core/design/liquid_glass.dart';
import '../../core/design/platform_capabilities.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/theme/app_tokens.dart';
import '../../generated/l10n/app_localizations.dart';
import '../fasting/fasting_log.dart';
import '../fasting/fasting_log_screen.dart';
import '../fasting/ramadan.dart';
import '../fasting/sunnah_fasting.dart';
import '../hijri_events/hijri_events.dart';
import '../hijri_events/hijri_events_screen.dart';
import '../prayer_times/widgets/hijri_month_grid.dart';
import '../tour/tour_targets.dart';

/// Islamic-year hub: Hijri month grid, selected-day detail, events and fasting.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _selected = _today;

  DateTime get _today {
    final now = clock.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext ctx) {
    final l10n = AppLocalizations.of(ctx);
    final reckoning = ref.watch(
      settingsProvider.select((s) => s.hijriReckoning),
    );
    final eventsAsync = ref.watch(hijriEventsProvider);
    final log = ref.watch(fastingLogProvider);
    final languageCode = Localizations.localeOf(ctx).languageCode;
    final locale = Localizations.localeOf(ctx);
    final theme = Theme.of(ctx);
    final today = _today;
    final selected = _selected;
    final events = eventsAsync.value;
    final dayEvents = events?.on(selected, reckoning) ?? const [];
    final sunnah = sunnahFastsOn(selected, reckoning: reckoning);
    final ramadanDay = ramadanDayOf(selected, reckoning);
    final fastStatus = log.statusOn(selected);
    final gregorian = DateFormat.yMMMMEEEEd(locale.toLanguageTag())
        .format(selected);
    final hijri = hijriDateLabel(l10n, selected, reckoning);

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: PlatformCapabilities.isApple,
      appBar: GlassTopBar(title: l10n.hijriCalendar),
      body: DesktopContentFrame(
        maxContentWidth: 640,
        child: ListView(
          controller: TourAnchorScope.maybeOf(ctx)?.scrollControllers[3],
          children: [
            TourTarget(
              control: TourControl.calendar,
              child: GlassCard(
                margin: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: HijriMonthGrid(
                  today: today,
                  selected: selected,
                  events: events,
                  hijriReckoning: reckoning,
                  onSelected: (day) => setState(() => _selected = day),
                ),
              ),
            ),
            GlassCard(
              margin: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gregorian,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (hijri != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        hijri,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (dayEvents.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        dayEvents
                            .map((e) => e.nameFor(languageCode))
                            .join(' · '),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    if (sunnah.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        sunnah.map((f) => sunnahFastName(l10n, f)).join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.accentOf(ctx),
                        ),
                      ),
                    ],
                    if (ramadanDay != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.ramadanTitle(ramadanDay),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (fastStatus != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        _fastStatusLabel(l10n, fastStatus),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _CalendarEntry(
              icon: Icons.event_outlined,
              title: l10n.hijriEvents,
              subtitle: l10n.hijriEventsSubtitle,
              builder: (_) => const HijriEventsScreen(),
            ),
            TourTarget(
              control: TourControl.fasting,
              child: _CalendarEntry(
                icon: Icons.nights_stay_outlined,
                title: l10n.fastingLog,
                subtitle: l10n.qadaOwed(log.qadaOwed),
                builder: (_) => const FastingLogScreen(),
              ),
            ),
            SizedBox(height: GlassNavBar.occupiedHeight(ctx) + AppSpacing.md),
          ],
        ),
      ),
    );
  }

  static String _fastStatusLabel(AppLocalizations l10n, FastStatus status) =>
      switch (status) {
        FastStatus.fasted => l10n.fastStatusFasted,
        FastStatus.missed => l10n.fastStatusMissed,
        FastStatus.excused => l10n.fastStatusExcused,
        FastStatus.qada => l10n.fastStatusQada,
      };
}

class _CalendarEntry extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final WidgetBuilder builder;

  const _CalendarEntry({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.builder,
  });

  @override
  Widget build(BuildContext ctx) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: PlatformListTile(
        leading: Icon(icon, color: AppColors.accentOf(ctx)),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.of(ctx).push(MaterialPageRoute<void>(builder: builder)),
      ),
    );
  }
}
