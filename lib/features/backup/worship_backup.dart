import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../quran/khatam.dart';
import '../quran/quran.dart';

/// Identifier for the on-device worship export JSON.
const worshipBackupFormat = 'bedug.worship.v1';

/// Snapshot of Quran worship progress for export/import. UI prefs
/// (text scale, page mode) are not included.
@immutable
class WorshipBackup {
  final DateTime exportedAt;
  final AyahRef? lastRead;

  /// Newest first, same order as [QuranReading.bookmarks].
  final List<AyahRef> bookmarks;
  final KhatamPlan? khatam;

  const WorshipBackup({
    required this.exportedAt,
    this.lastRead,
    this.bookmarks = const [],
    this.khatam,
  });

  Map<String, Object?> toJson() => {
    'format': worshipBackupFormat,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'quran': {
      'lastRead': lastRead?.toString(),
      'bookmarks': [for (final b in bookmarks) b.toString()],
      'khatam': khatam?.toJson(),
    },
  };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Parses [source]; throws [FormatException] when the format is wrong.
  static WorshipBackup decode(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      rethrow;
    }
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('worship backup must be a JSON object');
    }
    if (decoded['format'] != worshipBackupFormat) {
      throw const FormatException('unsupported worship backup format');
    }
    final exportedRaw = decoded['exportedAt'];
    if (exportedRaw is! String) {
      throw const FormatException('worship backup missing exportedAt');
    }
    final exportedAt = DateTime.parse(exportedRaw);
    final quran = decoded['quran'];
    if (quran is! Map<String, dynamic>) {
      throw const FormatException('worship backup missing quran');
    }
    final bookmarksRaw = quran['bookmarks'];
    final bookmarks = <AyahRef>[];
    if (bookmarksRaw != null) {
      if (bookmarksRaw is! List) {
        throw const FormatException('worship backup bookmarks must be a list');
      }
      for (final entry in bookmarksRaw) {
        final ref = AyahRef.tryParse(entry is String ? entry : null);
        if (ref != null) bookmarks.add(ref);
      }
    }
    final khatamRaw = quran['khatam'];
    final KhatamPlan? khatam;
    if (khatamRaw == null) {
      khatam = null;
    } else if (khatamRaw is Map<String, dynamic>) {
      khatam = KhatamPlan.tryParse(jsonEncode(khatamRaw));
    } else {
      throw const FormatException('worship backup khatam must be an object');
    }
    return WorshipBackup(
      exportedAt: exportedAt,
      lastRead: AyahRef.tryParse(quran['lastRead'] as String?),
      bookmarks: List.unmodifiable(bookmarks),
      khatam: khatam,
    );
  }
}
