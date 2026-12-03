import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Customer-facing App Store listing files (Guideline 2.3.10). Review notes
/// for App Review are excluded — they may mention platform specifics.
const _listingBasenames = {
  'description.txt',
  'release_notes.txt',
  'promotional_text.txt',
  'subtitle.txt',
  'name.txt',
  'keywords.txt',
};

/// Keep in sync with scripts/store_release_notes.py `_OTHER_PLATFORM`.
final _otherStores = RegExp(
  r'\b(?:android|google\s*play|play\s*store|play\s*console|'
  r'flathub|microsoft\s*store|github)\b',
  caseSensitive: false,
);

/// Case-sensitive so UI "windows" is allowed.
final _otherDesktopOs = RegExp(r'\b(?:Windows|Linux)\b');

void main() {
  test('App Store listing copy never names other platforms or stores', () {
    final root = Directory('store/app_store');
    expect(root.existsSync(), isTrue);
    final offenders = <String>[];
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.txt')) continue;
      final name = entity.uri.pathSegments.last;
      if (!_listingBasenames.contains(name)) continue;
      final text = entity.readAsStringSync();
      final hit =
          _otherStores.firstMatch(text) ?? _otherDesktopOs.firstMatch(text);
      if (hit != null) {
        offenders.add('${entity.path}: ${hit.group(0)}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Guideline 2.3.10: remove other-platform wording or use an '
          '"apple" changelog field. Offenders:\n${offenders.join('\n')}',
    );
  });
}
