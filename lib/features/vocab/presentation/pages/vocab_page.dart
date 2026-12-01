import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../quiz/data/sat_bank.dart';

class VocabPage extends StatefulWidget {
  const VocabPage({super.key});

  @override
  State<VocabPage> createState() => _VocabPageState();
}

class _VocabPageState extends State<VocabPage> {
  int _index = 0;
  bool _flipped = false;
  Set<String> _known = {};

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      setState(() => _known = (p.getStringList('sat_known') ?? []).toSet());
    });
  }

  Future<void> _mark(bool known) async {
    final w = satWords[_index].word;
    final p = await SharedPreferences.getInstance();
    setState(() {
      if (known) {
        _known.add(w);
      } else {
        _known.remove(w);
      }
      _flipped = false;
      _index = (_index + 1) % satWords.length;
    });
    p.setStringList('sat_known', _known.toList());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final w = satWords[_index];
    final knownPct = _known.length * 100 ~/ satWords.length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: _known.length / satWords.length,
                  ),
                ),
                const SizedBox(width: 12),
                Text('$knownPct%'),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _flipped = !_flipped),
                child: Card(
                  elevation: 2,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _flipped
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${w.word} (${w.pos})',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  w.definition,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '"${w.sentence}"',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  w.word,
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(w.pos, style: theme.textTheme.bodyMedium),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.tapToFlip,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _mark(false),
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.stillLearning),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _mark(true),
                    icon: const Icon(Icons.check),
                    label: Text(l10n.knowIt),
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
