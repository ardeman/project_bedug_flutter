import 'dart:io';

import 'package:bedug/features/asmaul_husna/asmaul_husna.dart';
import 'package:bedug/features/duas/duas.dart';
import 'package:bedug/features/dzikir/dzikir.dart';
import 'package:bedug/features/quran/quran.dart';
import 'package:bedug/features/recitation/recitation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = parseRecitationCatalog(
    File(recitationAsset).readAsStringSync(),
  );
  final index = parseQuranIndex(File(quranIndexAsset).readAsStringSync());
  final duas = parseDuaBook(File(dailyDuasAsset).readAsStringSync());
  final asma = parseAsmaulHusna(File(asmaulHusnaAsset).readAsStringSync());

  test('every mapped clip exists, and Quran ranges are real ayahs', () {
    expect(catalog.attribution, isNotEmpty);
    expect(catalog.items, isNotEmpty);
    for (final MapEntry(:key, :value) in catalog.items.entries) {
      if (value.isQuran) {
        expect(index.contains(value.quranFrom!), isTrue, reason: key);
        expect(index.contains(value.quranTo!), isTrue, reason: key);
        expect(value.quranFrom!.surah, value.quranTo!.surah, reason: key);
        expect(
          value.quranTo!.ayah,
          greaterThanOrEqualTo(value.quranFrom!.ayah),
          reason: key,
        );
      } else {
        expect(value.files, isNotEmpty, reason: key);
        for (final file in value.files) {
          expect(
            File('assets/content/recitation/$file').existsSync(),
            isTrue,
            reason: '$key $file',
          );
        }
      }
    }
  });

  test('Hisnul Muslim, after-prayer dzikir and the 99 names have audio', () {
    final hisnul = parseDzikirCollection(
      File(dzikirCollectionAssets['hisnul_muslim']!).readAsStringSync(),
    );
    for (var i = 0; i < hisnul.items.length; i++) {
      expect(
        catalog[dzikirRecitationKey(hisnul.id, i)],
        isNotNull,
        reason: 'hisnul $i',
      );
    }
    final afterPrayer = parseDzikirCollection(
      File(afterPrayerDzikirAsset).readAsStringSync(),
    );
    for (var i = 0; i < afterPrayer.items.length; i++) {
      expect(
        catalog[dzikirRecitationKey(afterPrayer.id, i)],
        isNotNull,
        reason: 'after prayer $i',
      );
    }
    for (var n = 1; n <= asma.names.length; n++) {
      expect(catalog[asmaRecitationKey(n)], isNotNull, reason: 'asma $n');
    }
  });

  test('daily duas keep a reading aid, and most have audio', () {
    var withAudio = 0;
    var total = 0;
    for (final category in duas.categories) {
      for (var i = 0; i < category.items.length; i++) {
        total++;
        expect(category.items[i].transliteration, isNotEmpty);
        if (catalog[duaRecitationKey(category.id, i)] != null) withAudio++;
      }
    }
    expect(withAudio, greaterThan(total ~/ 2));
  });

  test('Ratéb Siribèe\'s tahlil is not played as Al-Ahzab 41-42', () {
    final clip = catalog[dzikirRecitationKey('rateb_siribee', 3)];
    expect(clip, isNotNull);
    expect(clip!.isQuran, isFalse);
    expect(clip.files, isNotEmpty);
  });
}
