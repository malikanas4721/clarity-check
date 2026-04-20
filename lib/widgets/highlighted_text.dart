import 'package:flutter/material.dart';
import '../models/highlight_span.dart';

class HighlightedText extends StatelessWidget {
  final String text;
  final List<HighlightSpan> highlights;

  const HighlightedText({
    super.key,
    required this.text,
    required this.highlights,
  });

  Color _bgFor(BuildContext context, int severity) {
    final cs = Theme.of(context).colorScheme;
    return switch (severity) {
      3 => cs.errorContainer.withValues(alpha: 0.70),
      2 => cs.tertiaryContainer.withValues(alpha: 0.65),
      _ => cs.secondaryContainer.withValues(alpha: 0.60),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const Text('No text found.');
    if (highlights.isEmpty) return Text(text);

    final safe = highlights
        .where((h) => h.start >= 0 && h.end > h.start && h.end <= text.length)
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    final cleaned = <HighlightSpan>[];
    int lastEnd = -1;
    for (final h in safe) {
      if (h.start < lastEnd) continue;
      cleaned.add(h);
      lastEnd = h.end;
    }

    final spans = <InlineSpan>[];
    int cursor = 0;

    for (final h in cleaned) {
      if (cursor < h.start) {
        spans.add(TextSpan(text: text.substring(cursor, h.start)));
      }
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: _bgFor(context, h.severity),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              text.substring(h.start, h.end),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      );
      cursor = h.end;
    }

    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));

    return Text.rich(
      TextSpan(children: spans),
      style: const TextStyle(fontSize: 15, height: 1.35),
    );
  }
}
