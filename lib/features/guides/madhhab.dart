import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/locale_provider.dart';
import '../../generated/l10n/app_localizations.dart';

/// The four Sunni schools whose wudu and prayer practice the guides compare.
enum WorshipMadhhab { shafi, hanafi, maliki, hanbali }

/// How a school treats a step: obligatory, sunnah, or not done.
enum GuideRuling { wajib, sunnah, tidak }

const _kWorshipMadhhab = 'worship_madhhab';

/// The school whose practice the guides highlight. Stored by [WorshipMadhhab.name].
/// Until the user picks one, Hanafi Asr in Settings selects Hanafi, otherwise Shafi'i.
class WorshipMadhhabNotifier extends Notifier<WorshipMadhhab> {
  @override
  WorshipMadhhab build() {
    final stored = ref
        .read(sharedPreferencesProvider)
        .getString(_kWorshipMadhhab);
    for (final madhhab in WorshipMadhhab.values) {
      if (madhhab.name == stored) return madhhab;
    }
    return ref.read(settingsProvider).isHanafi
        ? WorshipMadhhab.hanafi
        : WorshipMadhhab.shafi;
  }

  Future<void> select(WorshipMadhhab madhhab) async {
    state = madhhab;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kWorshipMadhhab, madhhab.name);
  }
}

final worshipMadhhabProvider =
    NotifierProvider<WorshipMadhhabNotifier, WorshipMadhhab>(
      WorshipMadhhabNotifier.new,
    );

String worshipMadhhabLabel(AppLocalizations l10n, WorshipMadhhab madhhab) =>
    switch (madhhab) {
      WorshipMadhhab.shafi => l10n.madhabShafi,
      WorshipMadhhab.hanafi => l10n.madhabHanafi,
      WorshipMadhhab.maliki => l10n.madhabMaliki,
      WorshipMadhhab.hanbali => l10n.madhabHanbali,
    };

String guideRulingLabel(AppLocalizations l10n, GuideRuling ruling) =>
    switch (ruling) {
      GuideRuling.wajib => l10n.guideRulingWajib,
      GuideRuling.sunnah => l10n.guideRulingSunnah,
      GuideRuling.tidak => l10n.guideRulingNotDone,
    };
