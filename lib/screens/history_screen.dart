import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../utils/date_format.dart';
import '../widgets/clarity_scaffold.dart';
import '../widgets/section_card.dart';
import 'result_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final history = ref.watch(historyProvider);

    return ClarityScaffold(
      title: 'History',
      actions: [
        IconButton(
          tooltip: 'Clear history',
          onPressed: () async {
            await ref.read(historyProvider.notifier).clear();
          },
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      body: history.when(
        data: (items) {
          final filtered = q.trim().isEmpty
              ? items
              : items.where((r) => r.originalText.toLowerCase().contains(q.toLowerCase())).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: Column(
                    children: [
                      SectionCard(
                        title: 'Search',
                        subtitle: 'Find a past analysis quickly.',
                        child: TextField(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            hintText: 'Search by text…',
                          ),
                          onChanged: (v) => setState(() => q = v),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SectionCard(
                        title: 'Saved reports',
                        subtitle: 'Total saved: ${filtered.length}',
                        child: filtered.isEmpty
                            ? Text('No results.', style: TextStyle(color: cs.onSurfaceVariant))
                            : Column(
                          children: filtered.map((r) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => ResultScreen(report: r)),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.article_outlined),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              r.originalText,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w900),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              '${prettyDate(r.createdAt)} • Bias ${r.biasScore}/100 • ${r.tone}',
                                              style: TextStyle(color: cs.onSurfaceVariant),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.chevron_right),
                                    ],
                                  ),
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
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
