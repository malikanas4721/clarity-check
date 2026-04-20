import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/clarity_scaffold.dart';
import '../widgets/section_card.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClarityScaffold(
      title: 'Learning Mode',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                children: [
                  const SectionCard(
                    title: 'How this helps',
                    subtitle: 'Quick explanations so your report feels academic and fair.',
                    child: Text(
                      'ClarityCheck flags phrases that often make writing sound biased, emotional, or too absolute. '
                          'Use this page like a cheat sheet.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Absolute language',
                    subtitle: 'Words like “always”, “never”, “everyone”, “no one”.',
                    trailing: TextButton.icon(
                      onPressed: () => _copy(context, 'Everyone knows this always fails.'),
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copy example'),
                    ),
                    child: const Text(
                      'Why it’s flagged: it sounds like a fact without evidence.\n'
                          'Fix idea: add scope, data, or soften the claim.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Loaded language',
                    subtitle: 'Words that push the reader emotionally.',
                    trailing: TextButton.icon(
                      onPressed: () => _copy(context, 'This is obviously a terrible decision.'),
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copy example'),
                    ),
                    child: const Text(
                      'Why it’s flagged: it signals judgment.\n'
                          'Fix idea: describe the issue and evidence, not your reaction.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Hasty generalization',
                    subtitle: 'Big conclusion from small evidence.',
                    trailing: TextButton.icon(
                      onPressed: () => _copy(context, 'I saw one case, so this will happen to everyone.'),
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copy example'),
                    ),
                    child: const Text(
                      'Why it’s flagged: the conclusion is too broad.\n'
                          'Fix idea: say “in this case” or “in this sample”.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Appeal to emotion',
                    subtitle: 'Trying to win by emotion instead of reasons.',
                    trailing: TextButton.icon(
                      onPressed: () => _copy(context, 'If you disagree, you don’t care about people.'),
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copy example'),
                    ),
                    child: const Text(
                      'Why it’s flagged: it pressures the reader.\n'
                          'Fix idea: state the reasoning and supporting facts.',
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
