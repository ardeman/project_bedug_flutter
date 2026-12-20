import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'madhhab.dart';

const wuduGuideAsset = 'assets/content/guides/wudu.json';
const salatGuideAsset = 'assets/content/guides/salat.json';

/// One school's ruling and note for a guide step.
class GuideMadhhabNote {
  final GuideRuling ruling;
  final Map<String, String> note;

  const GuideMadhhabNote({required this.ruling, required this.note});

  String noteFor(String languageCode) => note[languageCode] ?? note['en'] ?? '';
}

/// One step of wudu or prayer, with every school's ruling beside it.
class GuideStep {
  final String id;
  final Map<String, String> title;
  final Map<String, String> body;
  final String? arabic;
  final String? transliteration;
  final Map<String, String> translation;
  final String reference;
  final Map<WorshipMadhhab, GuideMadhhabNote> madhhab;

  const GuideStep({
    required this.id,
    required this.title,
    required this.body,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
    required this.madhhab,
  });

  String titleFor(String languageCode) =>
      title[languageCode] ?? title['en'] ?? id;

  String bodyFor(String languageCode) => body[languageCode] ?? body['en'] ?? '';

  String? translationFor(String languageCode) => languageCode == 'ar'
      ? null
      : translation[languageCode] ?? translation['en'];
}

class WorshipGuide {
  final String id;
  final Map<String, String> source;
  final List<GuideStep> steps;

  const WorshipGuide({
    required this.id,
    required this.source,
    required this.steps,
  });

  String sourceFor(String languageCode) =>
      source[languageCode] ?? source['en'] ?? '';
}

WorshipGuide parseWorshipGuide(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return WorshipGuide(
    id: json['id'] as String,
    source: Map<String, String>.from(json['source'] as Map),
    steps: [
      for (final step in json['steps'] as List)
        GuideStep(
          id: step['id'] as String,
          title: Map<String, String>.from(step['title'] as Map),
          body: Map<String, String>.from(step['body'] as Map),
          arabic: step['arabic'] as String?,
          transliteration: step['transliteration'] as String?,
          translation: Map<String, String>.from(
            step['translation'] as Map? ?? const {},
          ),
          reference: step['reference'] as String,
          madhhab: {
            for (final madhhab in WorshipMadhhab.values)
              madhhab: GuideMadhhabNote(
                ruling: GuideRuling.values.byName(
                  (step['madhhab'] as Map)[madhhab.name]['ruling'] as String,
                ),
                note: Map<String, String>.from(
                  (step['madhhab'] as Map)[madhhab.name]['note'] as Map,
                ),
              ),
          },
        ),
    ],
  );
}

final wuduGuideProvider = FutureProvider<WorshipGuide>(
  (ref) async => parseWorshipGuide(await rootBundle.loadString(wuduGuideAsset)),
);

final salatGuideProvider = FutureProvider<WorshipGuide>(
  (ref) async =>
      parseWorshipGuide(await rootBundle.loadString(salatGuideAsset)),
);
