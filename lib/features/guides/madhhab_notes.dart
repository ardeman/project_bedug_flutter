import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../generated/l10n/app_localizations.dart';
import 'madhhab.dart';

/// The four schools' notes for one dua or dzikir, with [selected] highlighted.
class MadhhabNotes extends StatelessWidget {
  final Map<WorshipMadhhab, Map<String, String>> notes;
  final WorshipMadhhab selected;
  final String languageCode;

  const MadhhabNotes({
    super.key,
    required this.notes,
    required this.selected,
    required this.languageCode,
  });

  @override
  Widget build(BuildContext ctx) {
    if (notes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(ctx);
    final theme = Theme.of(ctx);
    final accent = AppColors.accentOf(ctx);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.guideOtherMadhhabs,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final madhhab in WorshipMadhhab.values)
          if (notes[madhhab] case final note?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text(
                '${worshipMadhhabLabel(l10n, madhhab)}: ${note[languageCode] ?? note['en'] ?? ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: madhhab == selected
                      ? accent
                      : theme.colorScheme.onSurface,
                  fontWeight: madhhab == selected ? FontWeight.bold : null,
                ),
              ),
            ),
      ],
    );
  }
}

Map<WorshipMadhhab, Map<String, String>> parseMadhhabNotes(Object? json) {
  if (json is! Map) return const {};
  return {
    for (final madhhab in WorshipMadhhab.values)
      if (json[madhhab.name] is Map)
        madhhab: Map<String, String>.from(json[madhhab.name] as Map),
  };
}
