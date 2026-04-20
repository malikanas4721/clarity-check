import '../models/analysis_request.dart';
import '../models/clarity_report.dart';
import '../models/highlight_span.dart';
import '../models/fallacy.dart';

class LocalAnalyzer {
  static ClarityReport analyze(AnalysisRequest req) {
    final text = req.text;
    final lower = text.toLowerCase();

    final highlights = <HighlightSpan>[];
    final fallacies = <Fallacy>[];
    final tips = <String>[];

    void addWordHighlight(String word, String label, int severity) {
      var start = 0;
      while (true) {
        final i = lower.indexOf(word, start);
        if (i == -1) break;
        highlights.add(HighlightSpan(start: i, end: i + word.length, label: label, severity: severity));
        start = i + word.length;
      }
    }

    const absolutes = ['always', 'never', 'everyone', 'no one', 'nobody', 'obviously', 'clearly'];
    for (final w in absolutes) {
      addWordHighlight(w, 'Absolute', 2);
    }

    const loaded = ['stupid', 'idiot', 'terrible', 'disgusting', 'hate', 'worst'];
    for (final w in loaded) {
      addWordHighlight(w, 'Loaded', 3);
    }

    // Simple fallacy triggers
    if (lower.contains('everyone') || lower.contains('no one') || lower.contains('nobody')) {
      fallacies.add(
        Fallacy(
          type: 'Hasty generalization',
          excerpt: 'Broad claim (everyone/no one)',
          explanation: 'The statement sounds universal without evidence or scope.',
          start: 0,
          end: 0,
          severity: 2,
        ),
      );
      tips.add('Avoid “everyone/no one”. Add scope like “in this sample” or “often”.');
    }

    final exclamations = '!'.allMatches(text).length;
    final caps = RegExp(r'\b[A-Z]{4,}\b').allMatches(text).length;

    final emotionalIntensity = (exclamations * 18 + caps * 15 + loaded.where(lower.contains).length * 20)
        .clamp(0, 100)
        .toDouble();
    final biasScore = (highlights.fold<int>(0, (a, h) => a + (h.severity * 9)))
        .clamp(0, 100)
        .toDouble();

    final tone = loaded.any(lower.contains)
        ? 'aggressive'
        : (absolutes.any(lower.contains) ? 'assertive' : 'neutral');

    // Simple sentiment
    const pos = ['good', 'great', 'excellent', 'improve', 'benefit', 'success'];
    const neg = ['bad', 'fail', 'failure', 'problem', 'wrong', 'terrible', 'worst', 'hate'];

    final posHits = pos.where(lower.contains).length;
    final negHits = neg.where(lower.contains).length;
    final total = (posHits + negHits).clamp(1, 999);
    final score = (posHits / total).clamp(0.0, 1.0);

    final sentimentLabel = score > 0.60
        ? 'positive'
        : (score < 0.40 ? 'negative' : 'neutral');

    // Simple rewrite
    String rewrite = '';
    if (req.includeRewrite) {
      rewrite = text;
      rewrite = rewrite.replaceAll(RegExp(r'\b(always|never|everyone|no one|nobody)\b', caseSensitive: false), 'often');
      rewrite = rewrite.replaceAll(RegExp(r'\b(obviously|clearly)\b', caseSensitive: false), '');
      rewrite = rewrite.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    }

    if (highlights.isEmpty) {
      tips.add('Your text looks mostly neutral. Nice.');
    } else {
      tips.add('Replace absolutes with measurable wording (often, in some cases, in this dataset).');
      if (loaded.any(lower.contains)) {
        tips.add('Try describing the issue and evidence instead of judgment words.');
      }
    }

    return ClarityReport(
      id: '',
      createdAt: DateTime.now(),
      originalText: text,
      language: req.language,
      sentimentLabel: sentimentLabel,
      sentimentScore: score,
      tone: tone,
      emotionalIntensity: emotionalIntensity,
      biasScore: biasScore,
      highlights: highlights,
      fallacies: fallacies,
      neutralRewrite: rewrite,
      tips: tips,
    );
  }
}
