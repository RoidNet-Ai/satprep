import 'dart:async';

import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/sat_model.dart';
import '../../domain/mistake_book.dart';

class SatRunner extends StatefulWidget {
  final List<SatQuestion> questions;
  final bool showTimer;
  final void Function(int correct, int total)? onDone;

  const SatRunner({
    super.key,
    required this.questions,
    this.showTimer = false,
    this.onDone,
  });

  @override
  State<SatRunner> createState() => _SatRunnerState();
}

class _SatRunnerState extends State<SatRunner> {
  int _index = 0;
  int? _picked;
  int _score = 0;
  int _seconds = 0;
  Timer? _timer;
  final List<bool> _correctness = [];

  @override
  void initState() {
    super.initState();
    if (widget.showTimer) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (mounted) setState(() => _seconds++);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pick(SatQuestion q, int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      final ok = i == q.answerIndex;
      _correctness.add(ok);
      if (ok) _score += 1;
    });
    MistakeBook.record(q.id, i == q.answerIndex);
    SharedPreferences.getInstance().then((prefs) {
      final raw = prefs.getStringList('sat_acc') ?? [];
      raw.add('${q.skill.name}|${i == q.answerIndex ? 1 : 0}');
      prefs.setStringList('sat_acc', raw.take(2000).toList());
    });
  }

  void _next() {
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _picked = null;
      });
    } else {
      _timer?.cancel();
      widget.onDone?.call(_score, widget.questions.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final q = widget.questions[_index];
    final answered = _picked != null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              if (widget.showTimer)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Chip(
                    avatar: const Icon(Icons.timer_outlined, size: 18),
                    label: Text(
                      '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
              Text(
                '${_index + 1}/${widget.questions.length}',
                style: theme.textTheme.titleSmall,
              ),
              const Spacer(),
              Text(
                '${l10n.correct}: $_score/${_correctness.length}',
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ),
        LinearProgressIndicator(value: (_index + 1) / widget.questions.length),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                q.question,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < q.options.length; i++)
                Card(
                  color: !answered
                      ? null
                      : i == q.answerIndex
                      ? Colors.green.shade100
                      : i == _picked
                      ? Colors.red.shade100
                      : null,
                  child: ListTile(
                    title: Text(q.options[i]),
                    onTap: () => _pick(q, i),
                  ),
                ),
              if (answered) ...[
                const SizedBox(height: 12),
                Card(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('${l10n.solution}: ${q.solution}'),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (answered)
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                _index < widget.questions.length - 1
                    ? l10n.nextQuestion
                    : l10n.finishQuiz,
              ),
            ),
          ),
      ],
    );
  }
}
