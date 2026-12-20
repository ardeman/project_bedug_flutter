import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../quran/quran.dart';

const recitationAsset = 'assets/content/recitation.json';

/// How one bundled Arabic text is recited.
class RecitationClip {
  /// Bundled files under `assets/content/recitation/`, played in order.
  final List<String> files;

  /// A Quran passage, played with the reader's murattal.
  final AyahRef? quranFrom;
  final AyahRef? quranTo;

  const RecitationClip.files(this.files) : quranFrom = null, quranTo = null;

  const RecitationClip.quran(AyahRef from, AyahRef to)
    : files = const [],
      quranFrom = from,
      quranTo = to;

  bool get isQuran => quranFrom != null;
}

class RecitationCatalog {
  final Map<String, String> attribution;
  final Map<String, RecitationClip> items;

  const RecitationCatalog({required this.attribution, required this.items});

  RecitationClip? operator [](String key) => items[key];
}

RecitationCatalog parseRecitationCatalog(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  final items = <String, RecitationClip>{};
  for (final entry in (json['items'] as Map<String, dynamic>).entries) {
    final value = entry.value as Map<String, dynamic>;
    final quran = value['quran'] as Map<String, dynamic>?;
    if (quran != null) {
      final surah = quran['surah'] as int;
      items[entry.key] = RecitationClip.quran(
        AyahRef(surah, quran['from'] as int),
        AyahRef(surah, quran['to'] as int),
      );
    } else {
      items[entry.key] = RecitationClip.files(
        List<String>.from(value['files'] as List),
      );
    }
  }
  return RecitationCatalog(
    attribution: Map<String, String>.from(json['attribution'] as Map),
    items: items,
  );
}

final recitationCatalogProvider = FutureProvider<RecitationCatalog>(
  (ref) async =>
      parseRecitationCatalog(await rootBundle.loadString(recitationAsset)),
);

String duaRecitationKey(String categoryId, int index) =>
    'dua:$categoryId:$index';

String dzikirRecitationKey(String collectionId, int index) =>
    'dzikir:$collectionId:$index';

String asmaRecitationKey(int number) => 'asma:$number';
