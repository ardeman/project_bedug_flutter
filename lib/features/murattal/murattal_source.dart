import '../quran/quran.dart';
import 'murattal.dart';

/// Turns a reciter and ayah into a streamable audio URL.
abstract class MurattalSource {
  Uri urlFor(Reciter reciter, AyahRef ayah);
}
