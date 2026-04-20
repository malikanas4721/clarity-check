import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../providers/app_providers.dart';
import '../utils/sample_texts.dart';
import '../utils/date_format.dart';
import '../widgets/clarity_scaffold.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'history_screen.dart';
import 'learn_screen.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _controller = TextEditingController();
  String _lang = 'en';
  bool _includeRewrite = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    final t = (data?.text ?? '').trim();
    if (t.isEmpty) return;
    _controller.text = t;
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    setState(() {});
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paste or type some text first.')),
      );
      return;
    }

    try {
      final report = await ref.read(analysisProvider.notifier).run(
        text,
        language: _lang,
        includeRewrite: _includeRewrite,
      );
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(report: report)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _showSamples() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Sample texts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            ...sampleTexts.map((s) {
              return Card(
                child: ListTile(
                  title: Text(s, maxLines: 3, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    _controller.text = s;
                    Navigator.pop(ctx);
                    setState(() {});
                  },
                ),
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final analysisState = ref.watch(analysisProvider);
    final historyState = ref.watch(historyProvider);
    final cs = Theme.of(context).colorScheme;

    return ClarityScaffold(
      title: 'Clarity Check',
      actions: [
        IconButton(
          tooltip: 'Learning mode',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LearnScreen())),
          icon: const Icon(Icons.school_outlined),
        ),
        IconButton(
          tooltip: 'History',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          icon: const Icon(Icons.history),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/logo/claritycheck_logo.svg',
                        width: 46,
                        height: 46,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'CLARITY  CHECK',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Clear writing. Calm tone. Better marks.',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Paste your paragraph, email, or report line. The app flags bias and tone, then suggests a neutral rewrite.',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),

                  SectionCard(
                    title: 'Editor',
                    subtitle: 'Write or paste your text below.',
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        TextButton.icon(
                          onPressed: _showSamples,
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: const Text('Samples'),
                        ),
                        TextButton.icon(
                          onPressed: _paste,
                          icon: const Icon(Icons.content_paste, size: 18),
                          label: const Text('Paste'),
                        ),
                        TextButton.icon(
                          onPressed: _controller.text.trim().isEmpty ? null : _clear,
                          icon: const Icon(Icons.clear, size: 18),
                          label: const Text('Clear'),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text('Language', style: TextStyle(fontWeight: FontWeight.w900)),
                            const SizedBox(width: 12),
                            DropdownButton<String>(
                              value: _lang,
                              items: const [
                                DropdownMenuItem(value: 'en', child: Text('English')),
                                DropdownMenuItem(value: 'ur', child: Text('Urdu')),
                              ],
                              onChanged: (v) => setState(() => _lang = v ?? 'en'),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Text('Rewrite', style: TextStyle(fontWeight: FontWeight.w800)),
                                Switch(
                                  value: _includeRewrite,
                                  onChanged: (v) => setState(() => _includeRewrite = v),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _controller,
                          maxLines: 9,
                          minLines: 7,
                          decoration: const InputDecoration(hintText: 'Paste text here…'),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              '${_controller.text.trim().length} chars',
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                            const Spacer(),
                            PrimaryButton(
                              label: 'Analyze',
                              icon: Icons.analytics_outlined,
                              loading: analysisState.isLoading,
                              onPressed: analysisState.isLoading ? null : _analyze,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Quick setup tip',
                    subtitle: 'If n8n is not connected yet, the app still shows demo results.',
                    child: TextButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                      icon: const Icon(Icons.link, size: 18),
                      label: const Text('Connect n8n in Settings'),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'Recent',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),

                  historyState.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return Text(
                          'No history yet. Run your first analysis.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        );
                      }
                      final top = items.take(4).toList();
                      return Column(
                        children: top.map((r) {
                          return Card(
                            child: ListTile(
                              title: Text(r.originalText, maxLines: 2, overflow: TextOverflow.ellipsis),
                              subtitle: Text('${prettyDate(r.createdAt)}  •  Bias ${r.biasScore}/100'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ResultScreen(report: r)),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    error: (e, _) => Text('Failed to load history: $e'),
                    loading: () => const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
