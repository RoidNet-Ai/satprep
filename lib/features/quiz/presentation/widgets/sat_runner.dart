import 'dart:async';

import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/notebook.dart';
import '../../data/sat_model.dart';
import '../../domain/mistake_book.dart';

/// Question runner in notebook-sticker style: one question per page,
/// big A-D sticker options, instant color feedback and a free worked
/// solution after every answer.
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
    final q = widget.questions[_index];
    final answered = _picked != null;
    const letters = ['A', 'B', 'C', 'D', 'E'];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Row(
            children: [
              StickerChip(
                text: '${_index + 1} / ${widget.questions.length}',
                icon: Icons.flag,
              ),
              const SizedBox(width: 8),
              if (widget.showTimer)
                StickerChip(
                  text:
                      '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}',
                  icon: Icons.timer,
                  color: AppColors.sky,
                ),
              const Spacer(),
              StickerChip(
                text: '${l10n.correct}: $_score',
                icon: Icons.star,
                color: AppColors.mint,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              for (var d = 0; d < widget.questions.length; d++)
                Expanded(
                  child: Container(
                    height: 9,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: d < _correctness.length
                          ? (_correctness[d]
                              ? AppColors.mint
                              : AppColors.coral)
                          : d == _index
                              ? AppColors.sunny
                              : AppColors.violetSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.ink, width: 1),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              StickerCard(
                tilt: -0.006,
                child: Text(
                  q.question,
                  // The SAT is English in every locale: an English sentence in
                  // an Arabic paragraph takes the paragraph's direction, so its
                  // closing "?" lands at the start of the line. Pin the
                  // paragraph direction, as the ASVAB, IELTS and PMP quiz
                  // screens already do.
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < q.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: StickerCard(
                    key: Key('option-$i'),
                    color: !answered
                        ? null
                        : i == q.answerIndex
                            ? const Color(0xFFD9F7EC)
                            : i == _picked
                                ? const Color(0xFFFFE1DE)
                                : null,
                    onTap: () => _pick(q, i),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.violet,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.ink, width: 2),
                          ),
                          child: Text(
                            letters[i],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            q.options[i],
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (answered && i == q.answerIndex)
                          const Icon(Icons.check_circle,
                              color: AppColors.mint, size: 28),
                        if (answered && i == _picked && i != q.answerIndex)
                          const Icon(Icons.cancel,
                              color: AppColors.coral, size: 28),
                      ],
                    ),
                  ),
                ),
              if (answered) ...[
                const SizedBox(height: 4),
                StickerCard(
                  color: AppColors.sunnySoft,
                  tilt: 0.006,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb,
                          color: AppColors.violet, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          // Label is Arabic, the worked solution is English:
                          // hold the English run in its own direction so its
                          // full stop stays at the end of the sentence.
                          '${l10n.solution}: \u2068${q.solution}\u2069',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (answered)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: SizedBox(
              width: double.infinity,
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
          ),
      ],
    );
  }
}
