import '../quran/quran.dart';
import 'murattal.dart';

/// Turns a reciter and ayah into a streamable audio URL (may hit the Worker).
abstract class MurattalSource {
  Future<Uri> urlFor(Reciter reciter, AyahRef ayah);
}
