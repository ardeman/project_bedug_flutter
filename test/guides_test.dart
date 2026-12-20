import 'dart:io';

import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/features/guides/guide_screen.dart';
import 'package:bedug/features/guides/guides.dart';
import 'package:bedug/features/guides/madhhab.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final languages = AppLocalizations.supportedLocales
      .map((l) => l.languageCode)
      .toSet();
  final translated = languages.difference({'ar'});
  final wudu = parseWorshipGuide(File(wuduGuideAsset).readAsStringSync());
  final salat = parseWorshipGuide(File(salatGuideAsset).readAsStringSync());

  test('wudu and prayer guides cite a source on every step and school', () {
    for (final guide in [wudu, salat]) {
      expect(guide.source.keys.toSet(), languages, reason: guide.id);
      expect(guide.steps, isNotEmpty, reason: guide.id);
      expect(
        guide.steps.map((s) => s.id).toSet(),
        hasLength(guide.steps.length),
        reason: guide.id,
      );
      for (final step in guide.steps) {
        final reason = '${guide.id} ${step.id}';
        expect(step.title.keys.toSet(), languages, reason: reason);
        expect(step.body.keys.toSet(), languages, reason: reason);
        expect(step.reference, contains(RegExp(r'\d')), reason: reason);
        expect(step.madhhab.keys.toSet(), WorshipMadhhab.values.toSet());
        for (final note in step.madhhab.values) {
          expect(note.note.keys.toSet(), languages, reason: reason);
        }
        if (step.arabic != null) {
          expect(step.transliteration, isNotEmpty, reason: reason);
          expect(step.translation.keys.toSet(), translated, reason: reason);
        }
      }
    }
  });

  test('the schools differ on wiping the head and on Fajr qunut', () {
    final head = wudu.steps.firstWhere((s) => s.id == 'head');
    expect(head.madhhab[WorshipMadhhab.shafi]!.ruling, GuideRuling.wajib);
    expect(
      head.madhhab[WorshipMadhhab.maliki]!.noteFor('en'),
      contains('whole head'),
    );
    final qunut = salat.steps.firstWhere((s) => s.id == 'qunut');
    expect(qunut.madhhab[WorshipMadhhab.shafi]!.ruling, GuideRuling.sunnah);
    expect(
      qunut.madhhab[WorshipMadhhab.hanafi]!.noteFor('en'),
      contains('Witr'),
    );
    expect(qunut.madhhab[WorshipMadhhab.hanbali]!.ruling, GuideRuling.tidak);
  });

  testWidgets('the wudu guide shows every school and can switch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          wuduGuideProvider.overrideWith((ref) async => wudu),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: GuideScreen.wudu(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wudu guide'), findsOneWidget);
    expect(find.text("Shafi'i"), findsWidgets);
    expect(find.text('Hanafi'), findsWidgets);
    expect(find.text('Maliki'), findsWidgets);
    expect(find.text('Hanbali'), findsWidgets);
    expect(find.text(wudu.steps.first.reference), findsOneWidget);
    expect(find.textContaining('Wiping a quarter of the head'), findsOneWidget);

    await tester.tap(find.text('Hanafi').first);
    await tester.pumpAndSettle();
    expect(prefs.getString('worship_madhhab'), 'hanafi');
  });
}
