import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/clarity_report.dart';
import '../widgets/clarity_scaffold.dart';
import '../widgets/section_card.dart';

class RewriteScreen extends StatelessWidget {
  final ClarityReport report;

  const RewriteScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClarityScaffold(
      title: 'Rewrite',
      actions: [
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 950;

          final original = SectionCard(
            title: 'Original',
            subtitle: 'Your text before rewriting.',
            child: Text(report.originalText),
          );

          final rewrite = SectionCard(
            title: 'Neutral rewrite',
            subtitle: 'Cleaner, calmer version.',
            child: report.neutralRewrite.isEmpty
                ? Text('Not available.', style: TextStyle(color: cs.onSurfaceVariant))
                : Text(report.neutralRewrite),
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1150),
                  child: isWide
                      ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: original),
                      const SizedBox(width: 16),
                      Expanded(child: rewrite),
                    ],
                  )
                      : Column(
                    children: [
                      original,
                      const SizedBox(height: 14),
                      rewrite,
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
