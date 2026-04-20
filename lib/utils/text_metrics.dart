int wordCount(String text) {
  return RegExp(r'\b\w+\b').allMatches(text).length;
}

String readingTimeLabel(String text) {
  final wc = wordCount(text);
  final minutes = (wc / 200).ceil();
  if (minutes <= 1) return '≈ 1 min read';
  return '≈ $minutes min read';
}
