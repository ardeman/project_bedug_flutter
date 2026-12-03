import 'dart:io';

import 'package:bedug/features/murattal/murattal.dart';
import 'package:bedug/features/murattal/murattal_download.dart';
import 'package:bedug/features/murattal/murattal_repeat.dart';
import 'package:bedug/features/murattal/sources/quran_foundation_source.dart';
import 'package:bedug/features/quran/quran.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const catalogJson = '''
{
  "defaultId": "alafasy",
  "reciters": [
    {
      "id": "alafasy",
      "source": "quran_foundation",
      "recitationId": "7",
      "name": {"en": "Alafasy", "id": "Alafasy", "ms": "Alafasy", "ar": "العفاسي"},
      "credit": {"en": "QF", "id": "QF", "ms": "QF", "ar": "QF"}
    },
    {
      "id": "sudais",
      "source": "quran_foundation",
      "recitationId": "3",
      "name": {"en": "Sudais", "id": "Sudais", "ms": "Sudais", "ar": "السديس"},
      "credit": {"en": "QF", "id": "QF", "ms": "QF", "ar": "QF"}
    }
  ]
}
''';

  test('an unknown stored reciter id falls back to the catalog default', () {
    final catalog = parseMurattalCatalog(catalogJson);
    expect(catalog.byId('missing').id, 'alafasy');
    expect(catalog.byId(null).id, 'alafasy');
    expect(catalog.byId('sudais').id, 'sudais');
    expect(catalog.byId('alafasy').recitationId, '7');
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
        expect(reciter.recitationId, isNotEmpty);
        expect(reciter.source, 'quran_foundation');
      }
    }
  });

  test('murattalFeatureProvider can be overridden off', () {
    final container = ProviderContainer(
      overrides: [murattalFeatureProvider.overrideWithValue(false)],
    );
    addTearDown(container.dispose);
    expect(murattalEnabled, isTrue);
    expect(container.read(murattalFeatureProvider), isFalse);
  });

  test('ayah file names stay SSSAAA.mp3 for private storage', () {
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

  test('QuranFoundationSource reads audioUrl from the Worker', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/murattal/ayah');
      expect(request.url.queryParameters['recitationId'], '7');
      expect(request.url.queryParameters['surah'], '2');
      expect(request.url.queryParameters['ayah'], '255');
      return http.Response(
        '{"audioUrl":"https://audio.qurancdn.com/Alafasy/mp3/002255.mp3"}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final source = QuranFoundationSource(
      baseUrl: 'https://example.test',
      client: client,
    );
    final reciter = parseMurattalCatalog(catalogJson).byId('alafasy');
    expect(
      await source.urlFor(reciter, const AyahRef(2, 255)),
      Uri.parse('https://audio.qurancdn.com/Alafasy/mp3/002255.mp3'),
    );
  });

  test(
    'download store prefers existing files and tracks reciter size',
    () async {
      final root = await Directory.systemTemp.createTemp('murattal_test_');
      addTearDown(() => root.delete(recursive: true));
      var fetched = 0;
      final client = MockClient((request) async {
        fetched++;
        if (request.url.path.contains('/api/murattal/ayah')) {
          return http.Response(
            '{"audioUrl":"https://cdn.example/a.mp3"}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response.bytes([1, 2, 3, 4], 200);
      });
      final source = QuranFoundationSource(
        baseUrl: 'https://example.test',
        client: client,
      );
      final store = MurattalDownloadStore(
        rootFactory: () async => root,
        client: client,
        source: source,
      );
      final catalog = parseMurattalCatalog(catalogJson);
      final reciter = catalog.byId('alafasy');
      const ayah = AyahRef(1, 1);

      expect(await store.localFile(reciter.id, ayah), isNull);
      final file = await store.downloadAyah(reciter, ayah);
      expect(await file.exists(), isTrue);
      expect(await store.isDownloaded(reciter.id, ayah), isTrue);
      expect(await store.localFile(reciter.id, ayah), isNotNull);
      expect(fetched, 2, reason: 'resolve URL then download bytes');

      await store.downloadAyah(reciter, ayah);
      expect(fetched, 2, reason: 'existing file must not re-fetch');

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
