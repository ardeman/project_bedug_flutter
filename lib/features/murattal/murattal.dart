import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/providers/locale_provider.dart';
import 'murattal_source.dart';
import 'sources/quran_foundation_source.dart';

/// Bundled reciter catalog.
const murattalRecitersAsset = 'assets/content/murattal/reciters.json';

/// On by default (Quran Foundation Developer Terms). Pass
/// `--dart-define=BEDUG_MURATTAL=false` to force off.
bool get murattalEnabled =>
    const bool.fromEnvironment('BEDUG_MURATTAL', defaultValue: true);

/// Overridable in tests.
final murattalFeatureProvider = Provider<bool>((ref) => murattalEnabled);

const _kMurattalReciter = 'murattal_reciter';

class Reciter {
  final String id;

  /// Which [MurattalSource] serves this reciter (`quran_foundation`).
  final String source;

  /// Quran Foundation ayah-by-ayah `recitation_id` (not chapter-reciter id).
  final String recitationId;
  final Map<String, String> name;
  final Map<String, String> credit;

  const Reciter({
    required this.id,
    required this.source,
    required this.recitationId,
    required this.name,
    required this.credit,
  });

  String nameFor(String languageCode) => name[languageCode] ?? name['en'] ?? id;

  String creditFor(String languageCode) =>
      credit[languageCode] ?? credit['en'] ?? '';
}

class MurattalCatalog {
  final String defaultId;
  final List<Reciter> reciters;

  const MurattalCatalog({required this.defaultId, required this.reciters});

  Reciter byId(String? id) {
    for (final r in reciters) {
      if (r.id == id) return r;
    }
    return reciters.firstWhere(
      (r) => r.id == defaultId,
      orElse: () => reciters.first,
    );
  }
}

MurattalCatalog parseMurattalCatalog(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  final reciters = [
    for (final r in json['reciters'] as List)
      Reciter(
        id: r['id'] as String,
        source: r['source'] as String,
        recitationId: (r['recitationId'] as Object?)?.toString() ?? '',
        name: Map<String, String>.from(r['name'] as Map),
        credit: Map<String, String>.from(r['credit'] as Map),
      ),
  ];
  if (reciters.isEmpty) {
    throw const FormatException('murattal catalog has no reciters');
  }
  for (final r in reciters) {
    if (r.recitationId.isEmpty) {
      throw FormatException('reciter ${r.id} missing recitationId');
    }
  }
  return MurattalCatalog(
    defaultId: json['defaultId'] as String? ?? reciters.first.id,
    reciters: reciters,
  );
}

final murattalCatalogProvider = FutureProvider<MurattalCatalog>((ref) async {
  return parseMurattalCatalog(
    await rootBundle.loadString(murattalRecitersAsset),
  );
});

class MurattalReciterNotifier extends Notifier<String?> {
  @override
  String? build() {
    if (!ref.watch(murattalFeatureProvider)) return null;
    return ref.read(sharedPreferencesProvider).getString(_kMurattalReciter);
  }

  Future<void> select(String id) async {
    state = id;
    await ref.read(sharedPreferencesProvider).setString(_kMurattalReciter, id);
  }
}

final murattalReciterIdProvider =
    NotifierProvider<MurattalReciterNotifier, String?>(
      MurattalReciterNotifier.new,
    );

/// The selected reciter once the catalog is loaded; null when murattal is off.
final selectedReciterProvider = FutureProvider<Reciter?>((ref) async {
  if (!ref.watch(murattalFeatureProvider)) return null;
  final catalog = await ref.watch(murattalCatalogProvider.future);
  return catalog.byId(ref.watch(murattalReciterIdProvider));
});

/// Shared HTTP client for murattal URL resolve and downloads.
final murattalHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Injectable so tests can swap the URL builder.
final murattalSourceProvider = Provider<MurattalSource>((ref) {
  return QuranFoundationSource(client: ref.watch(murattalHttpClientProvider));
});
