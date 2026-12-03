import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../quran/khatam.dart';
import '../quran/quran.dart';
import 'worship_backup.dart';

/// Builds a [WorshipBackup] from the current Quran reading and khatam state.
WorshipBackup buildWorshipBackup(WidgetRef ref, {DateTime? now}) {
  final reading = ref.read(quranReadingProvider.notifier).exportWorship();
  final khatam = ref.read(khatamProvider.notifier).exportWorship();
  return WorshipBackup(
    exportedAt: now ?? DateTime.now().toUtc(),
    lastRead: reading.lastRead,
    bookmarks: reading.bookmarks,
    khatam: khatam,
  );
}

/// Writes [backup] to prefs via the Quran and khatam notifiers (replace).
Future<void> applyWorshipBackup(WidgetRef ref, WorshipBackup backup) async {
  await ref
      .read(quranReadingProvider.notifier)
      .applyWorshipBackup(
        lastRead: backup.lastRead,
        bookmarks: backup.bookmarks,
      );
  await ref.read(khatamProvider.notifier).applyWorshipBackup(backup.khatam);
}

/// Shares a JSON file of the current worship backup.
Future<void> shareWorshipBackup(WidgetRef ref, {DateTime? now}) async {
  final backup = buildWorshipBackup(ref, now: now);
  final dir = await getTemporaryDirectory();
  final stamp = backup.exportedAt.toUtc().toIso8601String().replaceAll(':', '');
  final file = File('${dir.path}/bedug-worship-$stamp.json');
  await file.writeAsString(backup.encode());
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      subject: 'Bedug worship backup',
    ),
  );
}

/// Picks a JSON file and returns a validated [WorshipBackup], or null if
/// the user cancelled.
Future<WorshipBackup?> pickWorshipBackup() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['json'],
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return WorshipBackup.decode(String.fromCharCodes(bytes));
}
