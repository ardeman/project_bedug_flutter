import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../quran/quran.dart';
import '../murattal.dart';
import '../murattal_source.dart';

/// Resolves ayah audio through the Bedug Worker, which holds QF credentials.
class QuranFoundationSource implements MurattalSource {
  /// Production landing Worker; override in tests or local `wrangler dev`.
  static const defaultBaseUrl = 'https://bedug.ardeman.com';

  const QuranFoundationSource({
    this.baseUrl = defaultBaseUrl,
    required this.client,
  });

  final String baseUrl;
  final http.Client client;

  @override
  Future<Uri> urlFor(Reciter reciter, AyahRef ayah) async {
    final uri = Uri.parse('$baseUrl/api/murattal/ayah').replace(
      queryParameters: {
        'recitationId': reciter.recitationId,
        'surah': '${ayah.surah}',
        'ayah': '${ayah.ayah}',
      },
    );
    final response = await client.get(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('murattal ayah ${response.statusCode}', uri);
    }
    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic>) {
      throw http.ClientException('murattal ayah bad body', uri);
    }
    final audioUrl = body['audioUrl'] as String?;
    if (audioUrl == null || audioUrl.isEmpty) {
      throw http.ClientException('murattal ayah missing audioUrl', uri);
    }
    return Uri.parse(audioUrl);
  }
}
