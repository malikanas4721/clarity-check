import 'dart:math';

int wordCount(String text) {
  final words = RegExp(r"[A-Za-z0-9\u0600-\u06FF']+").allMatches(text);
  return words.length;
}

int sentenceCount(String text) {
  final s = RegExp(r'[.!?]+').allMatches(text).length;
  return max(1, s);
}

int _syllablesInWord(String w) {
  var word = w.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  if (word.isEmpty) return 0;

  // quick heuristic syllable counter
  final vowels = RegExp(r'[aeiouy]+');
  var count = vowels.allMatches(word).length;

  // silent e
  if (word.endsWith('e') && count > 1) count -= 1;

  return max(1, count);
}

int syllableCount(String text) {
  final words = RegExp(r"[A-Za-z']+").allMatches(text).map((m) => m.group(0)!).toList();
  if (words.isEmpty) return 0;
  return words.fold(0, (a, w) => a + _syllablesInWord(w));
}

double fleschReadingEase(String text) {
  final w = max(1, wordCount(text));
  final s = sentenceCount(text);
  final syl = max(1, syllableCount(text));

  final score = 206.835 - 1.015 * (w / s) - 84.6 * (syl / w);
  return score.clamp(0, 100).toDouble();
}

String readabilityLabel(double score) {
  if (score >= 80) return 'Easy';
  if (score >= 60) return 'Standard';
  if (score >= 40) return 'Hard';
  return 'Very hard';
}

String readingTimeLabel(String text) {
  final w = wordCount(text);
  final minutes = (w / 200.0);
  if (minutes < 1) return '< 1 min';
  return '${minutes.ceil()} min';
}
