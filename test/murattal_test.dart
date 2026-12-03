import 'dart:io';

import 'package:bedug/features/murattal/murattal.dart';
import 'package:bedug/features/murattal/murattal_download.dart';
import 'package:bedug/features/murattal/murattal_repeat.dart';
import 'package:bedug/features/murattal/sources/everyayah_source.dart';
import 'package:bedug/features/quran/quran.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const catalogJson = '''
{
  "defaultId": "alafasy_128",
  "reciters": [
    {
      "id": "alafasy_128",
      "source": "everyayah",
      "folder": "Alafasy_128kbps",
      "name": {"en": "Alafasy", "id": "Alafasy", "ms": "Alafasy", "ar": "العفاسي"},
      "credit": {"en": "EveryAyah", "id": "EveryAyah", "ms": "EveryAyah", "ar": "EveryAyah"}
    },
    {
      "id": "sudais_64",
      "source": "everyayah",
      "folder": "Abdurrahmaan_As-Sudais_64kbps",
      "name": {"en": "Sudais", "id": "Sudais", "ms": "Sudais", "ar": "السديس"},
      "credit": {"en": "EveryAyah", "id": "EveryAyah", "ms": "EveryAyah", "ar": "EveryAyah"}
    }
  ]
}
''';

  test('EveryAyah URLs pad surah and ayah to three digits', () {
    const source = EveryAyahSource();
    final reciter = parseMurattalCatalog(catalogJson).byId('alafasy_128');
    expect(
      source.urlFor(reciter, const AyahRef(1, 1)).toString(),
      'https://everyayah.com/data/Alafasy_128kbps/001001.mp3',
    );
    expect(
      source.urlFor(reciter, const AyahRef(2, 255)).toString(),
      'https://everyayah.com/data/Alafasy_128kbps/002255.mp3',
    );
  });

  test('an unknown stored reciter id falls back to the catalog default', () {
    final catalog = parseMurattalCatalog(catalogJson);
    expect(catalog.byId('missing').id, 'alafasy_128');
    expect(catalog.byId(null).id, 'alafasy_128');
    expect(catalog.byId('sudais_64').id, 'sudais_64');
  });

  test('bundled murattal catalog parses and names every language', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final catalog = parseMurattalCatalog(
      await rootBundle.loadString(murattalRecitersAsset),
    );
    expect(catalog.reciters, isNotEmpty);
    expect(catalog.byId(catalog.defaultId).id, catalog.defaultId);
    for (final language in const ['en', 'id', 'ms', 'ar']) {
      for (final reciter in catalog.reciters) {
        expect(reciter.nameFor(language), isNotEmpty);
        expect(reciter.creditFor(language), isNotEmpty);
      }
    }
  });

  test('murattalFeatureProvider can be overridden off while debug is on', () {
    final container = ProviderContainer(
      overrides: [murattalFeatureProvider.overrideWithValue(false)],
    );
    addTearDown(container.dispose);
    expect(murattalEnabled, isTrue);
    expect(container.read(murattalFeatureProvider), isFalse);
  });

  test('ayah file names match EveryAyah SSSAAA.mp3', () {
    expect(murattalAyahFileName(const AyahRef(1, 1)), '001001.mp3');
    expect(murattalAyahFileName(const AyahRef(2, 255)), '002255.mp3');
    expect(murattalAyahFileName(const AyahRef(114, 6)), '114006.mp3');
  });

  test('repeat advance math covers off, ayah and range', () {
    const current = AyahRef(1, 3);
    expect(
      nextMurattalAyah(
        current: current,
        ayahCount: 7,
        repeat: MurattalRepeat.off,
        rangeStart: 1,
        rangeEnd: 7,
      ),
      const AyahRef(1, 4),
    );
    expect(
      nextMurattalAyah(
        current: const AyahRef(1, 7),
        ayahCount: 7,
        repeat: MurattalRepeat.off,
        rangeStart: 1,
        rangeEnd: 7,
      ),
      isNull,
    );
    expect(
      nextMurattalAyah(
        current: current,
        ayahCount: 7,
        repeat: MurattalRepeat.ayah,
        rangeStart: 1,
        rangeEnd: 7,
      ),
      current,
    );
    expect(
      nextMurattalAyah(
        current: current,
        ayahCount: 7,
        repeat: MurattalRepeat.range,
        rangeStart: 2,
        rangeEnd: 4,
      ),
      const AyahRef(1, 4),
    );
    expect(
      nextMurattalAyah(
        current: const AyahRef(1, 4),
        ayahCount: 7,
        repeat: MurattalRepeat.range,
        rangeStart: 2,
        rangeEnd: 4,
      ),
      const AyahRef(1, 2),
    );
  });

  test('murattalRepeatFromName falls back for unknown prefs', () {
    expect(murattalRepeatFromName(null), MurattalRepeat.off);
    expect(murattalRepeatFromName('range'), MurattalRepeat.range);
    expect(murattalRepeatFromName('nope'), MurattalRepeat.off);
  });

  test(
    'download store prefers existing files and tracks reciter size',
    () async {
      final root = await Directory.systemTemp.createTemp('murattal_test_');
      addTearDown(() => root.delete(recursive: true));
      var fetched = 0;
      final client = MockClient((request) async {
        fetched++;
        return http.Response.bytes([1, 2, 3, 4], 200);
      });
      final store = MurattalDownloadStore(
        rootFactory: () async => root,
        client: client,
        source: const EveryAyahSource(),
      );
      final catalog = parseMurattalCatalog(catalogJson);
      final reciter = catalog.byId('alafasy_128');
      const ayah = AyahRef(1, 1);

      expect(await store.localFile(reciter.id, ayah), isNull);
      final file = await store.downloadAyah(reciter, ayah);
      expect(await file.exists(), isTrue);
      expect(await store.isDownloaded(reciter.id, ayah), isTrue);
      expect(await store.localFile(reciter.id, ayah), isNotNull);
      expect(fetched, 1);

      await store.downloadAyah(reciter, ayah);
      expect(fetched, 1, reason: 'existing file must not re-fetch');

      expect(await store.reciterBytes(reciter.id), 4);
      await store.deleteReciter(reciter.id);
      expect(await store.reciterBytes(reciter.id), 0);
      expect(await store.isDownloaded(reciter.id, ayah), isFalse);
    },
  );

  test('formatMurattalBytes uses KB and MB thresholds', () {
    expect(formatMurattalBytes(500), '500 B');
    expect(formatMurattalBytes(2048), '2.0 KB');
    expect(formatMurattalBytes(3 * 1024 * 1024), '3.0 MB');
  });
}
