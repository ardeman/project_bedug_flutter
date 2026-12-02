import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Spot gold per gram from goldprice.dev (keyless convert API).
@immutable
class GoldQuote {
  final int pricePerGram;
  final String currency;
  final DateTime fetchedAt;

  const GoldQuote({
    required this.pricePerGram,
    required this.currency,
    required this.fetchedAt,
  });
}

/// Quote currency for [languageCode] (app locale → goldprice.dev `to`).
String goldQuoteCurrencyForLocale(String languageCode) =>
    switch (languageCode) {
      'id' => 'IDR',
      'ms' => 'MYR',
      _ => 'USD',
    };

/// HTTP client for `GET /v1/convert` on goldprice.dev.
class GoldPriceClient {
  GoldPriceClient({Uri? baseUri, http.Client? httpClient})
    : baseUri = baseUri ?? Uri.parse('https://api.goldprice.dev'),
      _http = httpClient ?? http.Client();

  final Uri baseUri;
  final http.Client _http;

  /// Fetches one gram of spot gold in [currency] (e.g. `IDR`).
  ///
  /// Returns null on network or parse failure so callers keep the cache.
  Future<GoldQuote?> fetchPerGram(String currency) async {
    final code = currency.trim().toUpperCase();
    if (code.isEmpty) return null;
    final uri = baseUri.replace(
      path: '/v1/convert',
      queryParameters: {
        'from': 'XAU',
        'to': code,
        'amount': '1',
        'unit': 'gram',
      },
    );
    try {
      final response = await _http
          .get(uri)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      final body = _json(response.body);
      if (body == null) return null;
      final result = body['result'];
      final price = _wholeUnits(result);
      if (price == null || price <= 0) return null;
      final to = body['to'];
      final stamped = body['timestamp'];
      final fetchedAt = stamped is String
          ? (DateTime.tryParse(stamped)?.toUtc() ?? DateTime.now().toUtc())
          : DateTime.now().toUtc();
      return GoldQuote(
        pricePerGram: price,
        currency: to is String && to.isNotEmpty ? to.toUpperCase() : code,
        fetchedAt: fetchedAt,
      );
    } on Object {
      return null;
    }
  }

  static Map<String, Object?>? _json(String raw) {
    try {
      final value = jsonDecode(raw);
      return value is Map<String, Object?>
          ? value
          : value is Map
          ? value.cast<String, Object?>()
          : null;
    } on Object {
      return null;
    }
  }

  /// Whole currency units for the amount field (round half-up).
  static int? _wholeUnits(Object? value) {
    final n = switch (value) {
      int i => i.toDouble(),
      num x => x.toDouble(),
      String s => double.tryParse(s),
      _ => null,
    };
    if (n == null || !n.isFinite || n <= 0) return null;
    return n.round();
  }
}
