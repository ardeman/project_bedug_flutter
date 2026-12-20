import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/design/glass_controls.dart';
import '../../core/design/liquid_glass.dart';
import '../../core/design/platform_capabilities.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/recitation_card.dart';
import '../../generated/l10n/app_localizations.dart';
import 'guides.dart';
import 'madhhab.dart';

/// A step-by-step wudu or prayer guide: the chosen school's practice, the
/// other schools beside it, and the source of each step.
class GuideScreen extends ConsumerWidget {
  const GuideScreen.wudu({super.key}) : wudu = true;

  const GuideScreen.salat({super.key}) : wudu = false;

  final bool wudu;

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l10n = AppLocalizations.of(ctx);
    final languageCode = Localizations.localeOf(ctx).languageCode;
    final guide = ref.watch(wudu ? wuduGuideProvider : salatGuideProvider);
    final madhhab = ref.watch(worshipMadhhabProvider);

    return Scaffold(
      extendBodyBehindAppBar: PlatformCapabilities.isApple,
      appBar: GlassTopBar(title: wudu ? l10n.wuduGuide : l10n.salatGuide),
      body: guide.when(
        loading: () => const Center(child: AdaptiveSpinner()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(l10n.guideLoadError, textAlign: TextAlign.center),
          ),
        ),
        data: (guide) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              children: [
                const SizedBox(height: AppSpacing.sm),
                _MadhhabPicker(madhhab: madhhab),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xs,
                  ),
                  child: Text(
                    l10n.guideMadhhabHint,
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final step in guide.steps)
                  _GuideStepCard(
                    step: step,
                    languageCode: languageCode,
                    selected: madhhab,
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  child: Text(
                    l10n.dzikirSource(guide.sourceFor(languageCode)),
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MadhhabPicker extends ConsumerWidget {
  final WorshipMadhhab madhhab;

  const _MadhhabPicker({required this.madhhab});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l10n = AppLocalizations.of(ctx);
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        children: [
          PlatformListTile(
            leading: Icon(
              Icons.school_outlined,
              color: AppColors.accentOf(ctx),
            ),
            title: Text(l10n.madhab),
            subtitle: Text(worshipMadhhabLabel(l10n, madhhab)),
          ),
          for (final value in WorshipMadhhab.values)
            PlatformListTile(
              title: Text(worshipMadhhabLabel(l10n, value)),
              trailing: value == madhhab
                  ? Icon(Icons.check, color: AppColors.accentOf(ctx))
                  : null,
              onTap: () =>
                  ref.read(worshipMadhhabProvider.notifier).select(value),
            ),
        ],
      ),
    );
  }
}

class _GuideStepCard extends StatelessWidget {
  final GuideStep step;
  final String languageCode;
  final WorshipMadhhab selected;

  const _GuideStepCard({
    required this.step,
    required this.languageCode,
    required this.selected,
  });

  @override
  Widget build(BuildContext ctx) {
    final l10n = AppLocalizations.of(ctx);
    final theme = Theme.of(ctx);
    final accent = AppColors.accentOf(ctx);
    final arabic = step.arabic;
    final translation = step.translationFor(languageCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (arabic != null && step.transliteration != null)
          RecitationCard(
            title: step.titleFor(languageCode),
            arabic: arabic,
            transliteration: step.transliteration!,
            translation: translation,
            reference: step.reference,
          )
        else
          GlassCard(
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    step.titleFor(languageCode),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    step.reference,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(step.bodyFor(languageCode)),
                ],
              ),
            ),
          ),
        if (arabic != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Text(
              step.bodyFor(languageCode),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            children: [
              for (final madhhab in WorshipMadhhab.values)
                _MadhhabRow(
                  label: worshipMadhhabLabel(l10n, madhhab),
                  ruling: guideRulingLabel(l10n, step.madhhab[madhhab]!.ruling),
                  note: step.madhhab[madhhab]!.noteFor(languageCode),
                  selected: madhhab == selected,
                  accent: accent,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MadhhabRow extends StatelessWidget {
  final String label;
  final String ruling;
  final String note;
  final bool selected;
  final Color accent;

  const _MadhhabRow({
    required this.label,
    required this.ruling,
    required this.note,
    required this.selected,
    required this.accent,
  });

  @override
  Widget build(BuildContext ctx) {
    final theme = Theme.of(ctx);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : null,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$label · $ruling',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? accent : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(note, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
