import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/features/backup/worship_backup.dart';
import 'package:bedug/features/quran/khatam.dart';
import 'package:bedug/features/quran/quran.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final exportedAt = DateTime.utc(2026, 12, 3, 4, 5, 6);

  test('worship backup round-trips last-read, bookmarks and khatam', () {
    final backup = WorshipBackup(
      exportedAt: exportedAt,
      lastRead: const AyahRef(18, 10),
      bookmarks: const [AyahRef(2, 255), AyahRef(1, 1)],
      khatam: KhatamPlan(
        start: DateTime.utc(2026, 12, 1),
        finish: DateTime.utc(2026, 12, 30),
        from: const AyahRef(1, 7),
        reached: const AyahRef(2, 10),
      ),
    );
    final restored = WorshipBackup.decode(backup.encode());
    expect(restored.exportedAt, exportedAt);
    expect(restored.lastRead, const AyahRef(18, 10));
    expect(restored.bookmarks, const [AyahRef(2, 255), AyahRef(1, 1)]);
    expect(restored.khatam?.start, DateTime.utc(2026, 12, 1));
    expect(restored.khatam?.finish, DateTime.utc(2026, 12, 30));
    expect(restored.khatam?.from, const AyahRef(1, 7));
    expect(restored.khatam?.reached, const AyahRef(2, 10));
  });

  test('worship backup rejects an unsupported format', () {
    expect(
      () => WorshipBackup.decode(
        '{"format":"other","exportedAt":"2026-01-01T00:00:00Z","quran":{}}',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('worship backup drops invalid ayah strings and clears nulls', () {
    final json = '''
{
  "format": "bedug.worship.v1",
  "exportedAt": "2026-12-03T04:05:06.000Z",
  "quran": {
    "lastRead": null,
    "bookmarks": ["2:255", "nope", "1:1"],
    "khatam": null
  }
}
''';
    final backup = WorshipBackup.decode(json);
    expect(backup.lastRead, isNull);
    expect(backup.bookmarks, const [AyahRef(2, 255), AyahRef(1, 1)]);
    expect(backup.khatam, isNull);
  });

  test('applyWorshipBackup replaces reading and khatam prefs', () async {
    SharedPreferences.setMockInitialValues({
      'quran_last_read': '1:1',
      'quran_bookmarks': ['1:1'],
      'quran_khatam': '{"start":"2026-11-01T00:00:00.000Z","finish":"2026-11-30T00:00:00.000Z","from":null,"reached":"1:1"}',
      'quran_text_scale': 1.15,
      'quran_page_mode': false,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final backup = WorshipBackup(
      exportedAt: exportedAt,
      lastRead: const AyahRef(18, 10),
      bookmarks: const [AyahRef(2, 255)],
      khatam: null,
    );
    await container
        .read(quranReadingProvider.notifier)
        .applyWorshipBackup(
          lastRead: backup.lastRead,
          bookmarks: backup.bookmarks,
        );
    await container
        .read(khatamProvider.notifier)
        .applyWorshipBackup(backup.khatam);

    final reading = container.read(quranReadingProvider);
    expect(reading.lastRead, const AyahRef(18, 10));
    expect(reading.bookmarks, const [AyahRef(2, 255)]);
    expect(reading.textScale, 1.15);
    expect(reading.pageMode, isFalse);
    expect(container.read(khatamProvider), isNull);
    expect(prefs.getString('quran_last_read'), '18:10');
    expect(prefs.getStringList('quran_bookmarks'), ['2:255']);
    expect(prefs.getString('quran_khatam'), isNull);
  });
}
