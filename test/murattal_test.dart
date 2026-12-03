import 'package:bedug/features/murattal/murattal.dart';
import 'package:bedug/features/murattal/sources/everyayah_source.dart';
import 'package:bedug/features/quran/quran.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
