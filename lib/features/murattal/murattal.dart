import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/locale_provider.dart';
import 'murattal_source.dart';
import 'sources/everyayah_source.dart';

/// Bundled reciter catalog.
const murattalRecitersAsset = 'assets/content/murattal/reciters.json';

/// Store and release builds stay off until a written audio license lands.
/// Debug always has it; profile/device installs can pass
/// `--dart-define=BEDUG_MURATTAL=true`.
bool get murattalEnabled =>
    const bool.fromEnvironment('BEDUG_MURATTAL', defaultValue: false) ||
    kDebugMode;

/// Overridable in tests so release-gated UI can be asserted while debug is on.
final murattalFeatureProvider = Provider<bool>((ref) => murattalEnabled);

const _kMurattalReciter = 'murattal_reciter';

class Reciter {
  final String id;

  /// Which [MurattalSource] serves this reciter (`everyayah` today).
  final String source;

  /// EveryAyah folder name, such as `Alafasy_128kbps`.
  final String folder;
  final Map<String, String> name;
  final Map<String, String> credit;

  const Reciter({
    required this.id,
    required this.source,
    required this.folder,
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
        folder: r['folder'] as String,
        name: Map<String, String>.from(r['name'] as Map),
        credit: Map<String, String>.from(r['credit'] as Map),
      ),
  ];
  if (reciters.isEmpty) {
    throw const FormatException('murattal catalog has no reciters');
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
    if (!murattalEnabled) return null;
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
  if (!murattalEnabled) return null;
  final catalog = await ref.watch(murattalCatalogProvider.future);
  return catalog.byId(ref.watch(murattalReciterIdProvider));
});

/// Injectable so tests can swap the URL builder.
final murattalSourceProvider = Provider<MurattalSource>((ref) {
  return const EveryAyahSource();
});
