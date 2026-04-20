import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analysis_request.dart';
import '../providers/app_providers.dart';
import '../widgets/clarity_scaffold.dart';
import '../widgets/section_card.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _report = TextEditingController();
  final _analyze = TextEditingController();
  final _rewrite = TextEditingController();
  final _authHeader = TextEditingController(text: 'Authorization');
  final _authValue = TextEditingController();
  String _lang = 'en';
  bool _loaded = false;

  @override
  void dispose() {
    _report.dispose();
    _analyze.dispose();
    _rewrite.dispose();
    _authHeader.dispose();
    _authValue.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loaded) return;
    final store = ref.read(settingsStoreProvider);

    _report.text = (await store.getReportUrl()) ?? '';
    _analyze.text = (await store.getAnalyzeUrl()) ?? '';
    _rewrite.text = (await store.getRewriteUrl()) ?? '';
    _authHeader.text = (await store.getAuthHeader()) ?? 'Authorization';
    _authValue.text = (await store.getAuthValue()) ?? '';
    _lang = await store.getPreferredLang();

    _loaded = true;
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final store = ref.read(settingsStoreProvider);

    await store.setUrls(
      reportUrl: _report.text.trim(),
      analyzeUrl: _analyze.text.trim(),
      rewriteUrl: _rewrite.text.trim(),
    );

    await store.setAuthHeader(
      header: _authHeader.text.trim(),
      value: _authValue.text.trim(),
    );

    await store.setPreferredLang(_lang);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved.')));
  }

  Future<void> _testBackend() async {
    final url = _report.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a Report URL first.')),
      );
      return;
    }

    try {
      final svc = ref.read(n8nServiceProvider);
      final report = await svc.analyze(
        AnalysisRequest(
          text: 'Everyone knows this is obviously terrible and it will always fail.',
          language: 'en',
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connected ✅ Bias: ${report.biasScore}/100, Tone: ${report.tone}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Test failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _load();
    final mode = ref.watch(themeModeProvider);

    return ClarityScaffold(
      title: 'Settings',
      actions: [
        TextButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                children: [
                  SectionCard(
                    title: 'Backend webhooks',
                    subtitle: 'Connect your n8n endpoints here (Report URL is recommended).',
                    trailing: TextButton.icon(
                      onPressed: _testBackend,
                      icon: const Icon(Icons.wifi_tethering_outlined, size: 18),
                      label: const Text('Test'),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _report,
                          decoration: const InputDecoration(
                            labelText: 'Report URL (recommended)',
                            hintText: 'http://localhost:5678/webhook/clarity/report',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _analyze,
                          decoration: const InputDecoration(
                            labelText: 'Analyze URL (optional)',
                            hintText: 'http://localhost:5678/webhook/clarity/analyze',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _rewrite,
                          decoration: const InputDecoration(
                            labelText: 'Rewrite URL (optional)',
                            hintText: 'http://localhost:5678/webhook/clarity/rewrite',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Optional auth header',
                    subtitle: 'If your backend needs a token, set it here.',
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _authHeader,
                            decoration: const InputDecoration(labelText: 'Header name'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _authValue,
                            decoration: const InputDecoration(labelText: 'Header value'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Defaults',
                    subtitle: 'App preferences.',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Default language', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 220,
                              child: DropdownButtonFormField<String>(
                                key: ValueKey(_lang),
                                initialValue: _lang,
                                items: const [
                                  DropdownMenuItem(value: 'en', child: Text('English')),
                                  DropdownMenuItem(value: 'ur', child: Text('Urdu')),
                                ],
                                onChanged: (v) => setState(() => _lang = v ?? 'en'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Theme', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 220,
                              child: DropdownButtonFormField<ThemeMode>(
                                key: ValueKey(mode),
                                initialValue: mode,
                                items: const [
                                  DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                                  DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                                  DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                                ],
                                onChanged: (v) {
                                  if (v == null) return;
                                  ref.read(themeModeProvider.notifier).state = v;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Web note',
                    subtitle: 'Flutter Web needs CORS allowed on n8n.',
                    child: const Text(
                      'Your origin is usually: http://localhost:8933\n'
                          'If your web port changes, update N8N_CORS_ALLOW_ORIGIN to match.',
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
