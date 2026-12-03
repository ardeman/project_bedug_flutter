import '../../quran/quran.dart';
import '../murattal.dart';
import '../murattal_source.dart';

/// Per-ayah MP3s hosted by EveryAyah.com.
class EveryAyahSource implements MurattalSource {
  static const baseUrl = 'https://everyayah.com/data';

  const EveryAyahSource();

  @override
  Uri urlFor(Reciter reciter, AyahRef ayah) {
    final sss = ayah.surah.toString().padLeft(3, '0');
    final aaa = ayah.ayah.toString().padLeft(3, '0');
    return Uri.parse('$baseUrl/${reciter.folder}/$sss$aaa.mp3');
  }
}
