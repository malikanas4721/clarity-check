import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/clarity_report.dart';
import '../utils/date_format.dart';
import '../utils/readability.dart';
import '../widgets/clarity_scaffold.dart';
import '../widgets/highlighted_text.dart';
import '../widgets/info_chip.dart';
import '../widgets/section_card.dart';
import 'rewrite_screen.dart';

class ResultScreen extends StatelessWidget {
  final ClarityReport report;

  const ResultScreen({super.key, required this.report});

  String _scoreHint(double s) {  // ← Changed from int
    if (s >= 75) return 'High. Consider rewording key claims and absolutes.';
    if (s >= 45) return 'Medium. A few phrases may sound loaded or broad.';
    return 'Low. Mostly balanced and clear.';
  }

  String _emotionHint(double s) {  // ← Changed from int
    if (s >= 75) return 'Strong emotion detected. Tone may feel intense.';
    if (s >= 45) return 'Moderate emotion. Could be softened a bit.';
    return 'Calm tone overall.';
  }

  Future<Uint8List> _buildPdf(ClarityReport r) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(24),
        build: (ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'ClarityCheck Report',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text('Created: ${prettyDate(r.createdAt)}'),
              pw.SizedBox(height: 12),
              pw.Text('Bias score: ${r.biasScore.toInt()}/100'),  // ← Added .toInt()
              pw.Text('Emotional intensity: ${r.emotionalIntensity.toInt()}/100'),  // ← Added .toInt()
              pw.Text('Tone: ${r.tone}'),
              pw.Text('Sentiment: ${r.sentimentLabel} (${r.sentimentScore.toStringAsFixed(2)})'),
              pw.SizedBox(height: 12),
              pw.Text('Original text', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.Text(r.originalText),
              pw.SizedBox(height: 12),
              pw.Text('Neutral rewrite', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.Text(r.neutralRewrite.isEmpty ? 'Not available' : r.neutralRewrite),
              pw.SizedBox(height: 12),
              pw.Text('Tips', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              if (r.tips.isEmpty)
                pw.Text('No tips returned.')
              else
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: r.tips.map((t) => pw.Bullet(text: t)).toList(),
                ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  List<_HighlightRow> _extractHighlightRows() {
    final rows = <_HighlightRow>[];
    for (final h in report.highlights) {
      final start = h.start.clamp(0, report.originalText.length);
      final end = h.end.clamp(0, report.originalText.length);
      final phrase = report.originalText.substring(start, end);
      rows.add(_HighlightRow(label: h.label, severity: h.severity, phrase: phrase));
    }
    return rows;
  }

  Widget _scoreCard(
      BuildContext context, {
        required String title,
        required double value,  // ← Changed from int
        required String hint,
      }) {
    final cs = Theme.of(context).colorScheme;
    final v = (value / 100).clamp(0.0, 1.0);

    return SectionCard(
      title: title,
      subtitle: hint,
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: v,
                  strokeWidth: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                ),
                Text('${value.toInt()}', style: const TextStyle(fontWeight: FontWeight.w900)),  // ← Added .toInt() for display
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              value >= 75 ? 'Needs attention' : (value >= 45 ? 'Could improve' : 'Looks good'),
              style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final highlightRows = _extractHighlightRows();

    final words = wordCount(report.originalText);
    final readTime = readingTimeLabel(report.originalText);
    final ease = fleschReadingEase(report.originalText);
    final easeLabel = readabilityLabel(ease);

    return DefaultTabController(
      length: 4,
      child: ClarityScaffold(
        title: 'Results',
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () async {
              final bytes = await _buildPdf(report);
              await Printing.sharePdf(bytes: bytes, filename: 'claritycheck_report.pdf');
            },
          ),
          IconButton(
            tooltip: 'Copy rewrite',
            icon: const Icon(Icons.copy),
            onPressed: report.neutralRewrite.isEmpty
                ? null
                : () async {
              await Clipboard.setData(ClipboardData(text: report.neutralRewrite));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Rewrite copied.')),
                );
              }
            },
          ),
        ],
        bottom: const TabBar(
          isScrollable: true,
          tabs: [
            Tab(icon: Icon(Icons.dashboard_outlined), text: 'Overview'),
            Tab(icon: Icon(Icons.highlight_alt_outlined), text: 'Highlights'),
            Tab(icon: Icon(Icons.rule_folder_outlined), text: 'Fallacies'),
            Tab(icon: Icon(Icons.auto_fix_high_outlined), text: 'Rewrite'),
          ],
        ),
        body: TabBarView(
          children: [
            // Overview
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _scoreCard(
                                context,
                                title: 'Bias score',
                                value: report.biasScore,
                                hint: _scoreHint(report.biasScore),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _scoreCard(
                                context,
                                title: 'Emotional intensity',
                                value: report.emotionalIntensity,
                                hint: _emotionHint(report.emotionalIntensity),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SectionCard(
                          title: 'Summary',
                          subtitle: 'Tone, sentiment, readability, and quick flags.',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  InfoChip(
                                    label: 'Tone: ${report.tone}',
                                    icon: Icons.record_voice_over_outlined,
                                  ),
                                  InfoChip(
                                    label: 'Sentiment: ${report.sentimentLabel}',
                                    icon: Icons.mood_outlined,
                                  ),
                                  InfoChip(
                                    label: 'Saved: ${prettyDate(report.createdAt)}',
                                    icon: Icons.schedule,
                                  ),
                                  InfoChip(
                                    label: 'Language: ${report.language.toUpperCase()}',
                                    icon: Icons.language,
                                  ),
                                  InfoChip(
                                    label: 'Flags: ${report.highlights.length}',
                                    icon: Icons.flag_outlined,
                                  ),

                                  // ✅ Added metrics chips
                                  InfoChip(
                                    label: 'Words: $words',
                                    icon: Icons.text_fields,
                                  ),
                                  InfoChip(
                                    label: 'Read: $readTime',
                                    icon: Icons.timer_outlined,
                                  ),
                                  InfoChip(
                                    label: 'Readability: $easeLabel',
                                    icon: Icons.menu_book_outlined,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'What stood out',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (highlightRows.isEmpty)
                                Text(
                                  'No highlighted phrases detected.',
                                  style: TextStyle(color: cs.onSurfaceVariant),
                                )
                              else
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: highlightRows.take(10).map((r) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                                      ),
                                      child: Text(
                                        '${r.label} • ${r.phrase}',
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                    );
                                  }).toList(),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SectionCard(
                          title: 'Original text',
                          subtitle: 'This is what you analyzed.',
                          child: Text(report.originalText),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Highlights
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: Column(
                      children: [
                        SectionCard(
                          title: 'Highlighted text',
                          subtitle: 'Marked phrases may sound absolute, loaded, or broad.',
                          child: HighlightedText(text: report.originalText, highlights: report.highlights),
                        ),
                        const SizedBox(height: 14),
                        SectionCard(
                          title: 'Flag list',
                          subtitle: 'Each item shows what was flagged.',
                          child: highlightRows.isEmpty
                              ? Text('No flags detected.', style: TextStyle(color: cs.onSurfaceVariant))
                              : Column(
                            children: highlightRows.map((r) {
                              final badge = r.severity >= 3 ? 'High' : (r.severity == 2 ? 'Medium' : 'Low');
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(999),
                                          color: cs.primaryContainer.withValues(alpha: 0.28),
                                          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                                        ),
                                        child: Text(
                                          '$badge • ${r.label}',
                                          style: const TextStyle(fontWeight: FontWeight.w800),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          '“${r.phrase}”',
                                          style: TextStyle(color: cs.onSurfaceVariant),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Fallacies
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: SectionCard(
                      title: 'Possible fallacies',
                      subtitle: 'This improves when your n8n workflow/LLM is connected.',
                      child: report.fallacies.isEmpty
                          ? Text('No fallacies returned.', style: TextStyle(color: cs.onSurfaceVariant))
                          : Column(
                        children: report.fallacies.map((f) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(f.type, style: const TextStyle(fontWeight: FontWeight.w900)),
                                  const SizedBox(height: 8),
                                  Text('“${f.excerpt}”', style: TextStyle(color: cs.onSurfaceVariant)),
                                  const SizedBox(height: 8),
                                  Text(f.explanation),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Rewrite
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: Column(
                      children: [
                        SectionCard(
                          title: 'Neutral rewrite',
                          subtitle: 'A calmer version that keeps your meaning.',
                          trailing: TextButton.icon(
                            onPressed: report.neutralRewrite.isEmpty
                                ? null
                                : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => RewriteScreen(report: report)),
                              );
                            },
                            icon: const Icon(Icons.compare_arrows),
                            label: const Text('Compare'),
                          ),
                          child: report.neutralRewrite.isEmpty
                              ? Text('Rewrite not available.', style: TextStyle(color: cs.onSurfaceVariant))
                              : Text(report.neutralRewrite),
                        ),
                        const SizedBox(height: 14),
                        SectionCard(
                          title: 'Quick tips',
                          subtitle: 'Simple improvements you can apply immediately.',
                          child: report.tips.isEmpty
                              ? Text('No tips returned.', style: TextStyle(color: cs.onSurfaceVariant))
                              : Column(
                            children: report.tips.map((t) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.check_circle_outline, size: 18),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(t)),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightRow {
  final String label;
  final int severity;
  final String phrase;

  const _HighlightRow({
    required this.label,
    required this.severity,
    required this.phrase,
  });
}
