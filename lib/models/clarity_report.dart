import 'fallacy.dart';
import 'highlight_span.dart';

class ClarityReport {
  final String id;
  final DateTime createdAt;

  final String originalText;
  final String language;

  final String sentimentLabel;
  final double sentimentScore;

  final String tone;
  final double emotionalIntensity;  // ← Changed from int to double
  final double biasScore;           // ← Changed from int to double

  final List<HighlightSpan> highlights;
  final List<Fallacy> fallacies;

  final String neutralRewrite;
  final List<String> tips;

  const ClarityReport({
    required this.id,
    required this.createdAt,
    required this.originalText,
    required this.language,
    required this.sentimentLabel,
    required this.sentimentScore,
    required this.tone,
    required this.emotionalIntensity,
    required this.biasScore,
    required this.highlights,
    required this.fallacies,
    required this.neutralRewrite,
    required this.tips,
  });

  factory ClarityReport.fromJson(Map<String, dynamic> json) {
    final highlightsJson = (json['highlights'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => HighlightSpan.fromJson(e.cast<String, dynamic>()))
        .toList();

    final fallaciesJson = (json['fallacies'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Fallacy.fromJson(e.cast<String, dynamic>()))
        .toList();

    return ClarityReport(
      id: (json['id'] ?? '') as String,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '') as String) ?? DateTime.now(),
      originalText: (json['originalText'] ?? '') as String,
      language: (json['language'] ?? 'en') as String,
      sentimentLabel: (json['sentimentLabel'] ?? 'neutral') as String,
      sentimentScore: ((json['sentimentScore'] ?? 0.0) as num).toDouble(),
      tone: (json['tone'] ?? 'neutral') as String,
      emotionalIntensity: ((json['emotionalIntensity'] ?? 0.0) as num).toDouble(),  // ← Fixed
      biasScore: ((json['biasScore'] ?? 0.0) as num).toDouble(),                    // ← Fixed
      highlights: highlightsJson,
      fallacies: fallaciesJson,
      neutralRewrite: (json['neutralRewrite'] ?? '') as String,
      tips: (json['tips'] as List? ?? const []).map((e) => '$e').toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'originalText': originalText,
    'language': language,
    'sentimentLabel': sentimentLabel,
    'sentimentScore': sentimentScore,
    'tone': tone,
    'emotionalIntensity': emotionalIntensity,
    'biasScore': biasScore,
    'highlights': highlights.map((e) => e.toJson()).toList(),
    'fallacies': fallacies.map((e) => e.toJson()).toList(),
    'neutralRewrite': neutralRewrite,
    'tips': tips,
  };
}