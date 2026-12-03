import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../quran/quran.dart';
import 'murattal.dart';
import 'murattal_source.dart';

/// `001001.mp3`-style name matching EveryAyah files.
String murattalAyahFileName(AyahRef ayah) {
  final sss = ayah.surah.toString().padLeft(3, '0');
  final aaa = ayah.ayah.toString().padLeft(3, '0');
  return '$sss$aaa.mp3';
}

/// Injectable roots and HTTP for tests.
typedef MurattalRootFactory = Future<Directory> Function();

final murattalRootFactoryProvider = Provider<MurattalRootFactory>((ref) {
  return () async {
    final support = await getApplicationSupportDirectory();
    final root = Directory('${support.path}/murattal');
    if (!await root.exists()) await root.create(recursive: true);
    return root;
  };
});

final murattalHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

class MurattalDownloadStore {
  MurattalDownloadStore({
    required this.rootFactory,
    required this.client,
    required this.source,
  });

  final MurattalRootFactory rootFactory;
  final http.Client client;
  final MurattalSource source;

  Future<Directory> _reciterDir(String reciterId) async {
    final root = await rootFactory();
    final dir = Directory('${root.path}/$reciterId');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> fileFor(String reciterId, AyahRef ayah) async {
    final dir = await _reciterDir(reciterId);
    return File('${dir.path}/${murattalAyahFileName(ayah)}');
  }

  Future<bool> isDownloaded(String reciterId, AyahRef ayah) async {
    return (await fileFor(reciterId, ayah)).exists();
  }

  /// Local file when present; otherwise null (caller streams).
  Future<File?> localFile(String reciterId, AyahRef ayah) async {
    final file = await fileFor(reciterId, ayah);
    return await file.exists() ? file : null;
  }

  Future<File> downloadAyah(Reciter reciter, AyahRef ayah) async {
    final file = await fileFor(reciter.id, ayah);
    if (await file.exists()) return file;
    final uri = source.urlFor(reciter, ayah);
    final response = await client.get(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('download failed (${response.statusCode})', uri: uri);
    }
    await file.writeAsBytes(response.bodyBytes, flush: true);
    return file;
  }

  /// Downloads every ayah in [surah] (1…[ayahCount]); skips files already kept.
  Future<void> downloadSurah(
    Reciter reciter,
    int surah, {
    required int ayahCount,
    void Function(int done, int total)? onProgress,
  }) async {
    for (var n = 1; n <= ayahCount; n++) {
      await downloadAyah(reciter, AyahRef(surah, n));
      onProgress?.call(n, ayahCount);
    }
  }

  Future<void> deleteAyah(String reciterId, AyahRef ayah) async {
    final file = await fileFor(reciterId, ayah);
    if (await file.exists()) await file.delete();
  }

  Future<void> deleteSurah(
    String reciterId,
    int surah, {
    required int ayahCount,
  }) async {
    for (var n = 1; n <= ayahCount; n++) {
      await deleteAyah(reciterId, AyahRef(surah, n));
    }
  }

  Future<void> deleteReciter(String reciterId) async {
    final root = await rootFactory();
    final dir = Directory('${root.path}/$reciterId');
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Bytes used by one reciter's folder (0 when missing).
  Future<int> reciterBytes(String reciterId) async {
    final root = await rootFactory();
    final dir = Directory('${root.path}/$reciterId');
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }
}

final murattalDownloadStoreProvider = Provider<MurattalDownloadStore>((ref) {
  return MurattalDownloadStore(
    rootFactory: ref.watch(murattalRootFactoryProvider),
    client: ref.watch(murattalHttpClientProvider),
    source: ref.watch(murattalSourceProvider),
  );
});

/// Bumped after downloads/deletes so storage UI refreshes.
class MurattalStorageTickNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final murattalStorageTickProvider =
    NotifierProvider<MurattalStorageTickNotifier, int>(
      MurattalStorageTickNotifier.new,
    );

/// In-flight surah (or single-ayah) download progress for UI.
class MurattalDownloadProgress {
  const MurattalDownloadProgress({
    this.done = 0,
    this.total = 0,
    this.reciterId,
    this.surah,
  });

  static const idle = MurattalDownloadProgress();

  final int done;
  final int total;
  final String? reciterId;
  final int? surah;

  bool get active => total > 0 && done < total;
}

class MurattalDownloadProgressNotifier
    extends Notifier<MurattalDownloadProgress> {
  @override
  MurattalDownloadProgress build() => MurattalDownloadProgress.idle;

  void set(MurattalDownloadProgress progress) => state = progress;

  void clear() => state = MurattalDownloadProgress.idle;
}

final murattalDownloadProgressProvider =
    NotifierProvider<
      MurattalDownloadProgressNotifier,
      MurattalDownloadProgress
    >(MurattalDownloadProgressNotifier.new);

/// Whether [ayah] is on disk for the selected reciter.
final murattalAyahDownloadedProvider = FutureProvider.family<bool, AyahRef>((
  ref,
  ayah,
) async {
  if (!ref.watch(murattalFeatureProvider)) return false;
  ref.watch(murattalStorageTickProvider);
  final catalog = await ref.watch(murattalCatalogProvider.future);
  final reciter = catalog.byId(ref.watch(murattalReciterIdProvider));
  return ref.read(murattalDownloadStoreProvider).isDownloaded(reciter.id, ayah);
});

/// Human-readable byte size for storage rows.
String formatMurattalBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
}

/// Download / delete helpers that bump storage UI after changes.
class MurattalDownloadController {
  MurattalDownloadController(this._ref);

  final Ref _ref;

  MurattalDownloadStore get _store => _ref.read(murattalDownloadStoreProvider);

  Future<Reciter?> _reciter() async {
    if (!_ref.read(murattalFeatureProvider)) return null;
    final catalog = await _ref.read(murattalCatalogProvider.future);
    return catalog.byId(_ref.read(murattalReciterIdProvider));
  }

  Future<void> downloadAyah(AyahRef ayah) async {
    final reciter = await _reciter();
    if (reciter == null) return;
    final progress = _ref.read(murattalDownloadProgressProvider.notifier);
    progress.set(
      MurattalDownloadProgress(
        done: 0,
        total: 1,
        reciterId: reciter.id,
        surah: ayah.surah,
      ),
    );
    try {
      await _store.downloadAyah(reciter, ayah);
      progress.set(
        MurattalDownloadProgress(
          done: 1,
          total: 1,
          reciterId: reciter.id,
          surah: ayah.surah,
        ),
      );
    } finally {
      progress.clear();
      _ref.read(murattalStorageTickProvider.notifier).bump();
    }
  }

  Future<void> downloadSurah(int surah, {required int ayahCount}) async {
    final reciter = await _reciter();
    if (reciter == null) return;
    final progress = _ref.read(murattalDownloadProgressProvider.notifier);
    progress.set(
      MurattalDownloadProgress(
        done: 0,
        total: ayahCount,
        reciterId: reciter.id,
        surah: surah,
      ),
    );
    try {
      await _store.downloadSurah(
        reciter,
        surah,
        ayahCount: ayahCount,
        onProgress: (done, total) {
          progress.set(
            MurattalDownloadProgress(
              done: done,
              total: total,
              reciterId: reciter.id,
              surah: surah,
            ),
          );
        },
      );
    } finally {
      progress.clear();
      _ref.read(murattalStorageTickProvider.notifier).bump();
    }
  }

  Future<void> deleteAyah(AyahRef ayah) async {
    final reciter = await _reciter();
    if (reciter == null) return;
    await _store.deleteAyah(reciter.id, ayah);
    _ref.read(murattalStorageTickProvider.notifier).bump();
  }

  Future<void> deleteReciter(String reciterId) async {
    await _store.deleteReciter(reciterId);
    _ref.read(murattalStorageTickProvider.notifier).bump();
  }
}

final murattalDownloadControllerProvider = Provider<MurattalDownloadController>(
  (ref) => MurattalDownloadController(ref),
);
