import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/app_routes.dart';
import '../../../../core/monetization/free_tier.dart';
import '../../../../core/services/premium_service.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/notebook.dart';
import '../../../../core/widgets/rewarded_button.dart';
import '../../../quiz/data/sat_bank.dart';

/// Word-card deck as notebook stickers. 35% of the deck is free
/// (21 of 60); locked cards show a lock, a rewarded +10 entry and the
/// Pro path instead of the word.
class VocabPage extends ConsumerStatefulWidget {
  const VocabPage({super.key});

  @override
  ConsumerState<VocabPage> createState() => _VocabPageState();
}

class _VocabPageState extends ConsumerState<VocabPage> {
  int _index = 0;
  bool _flipped = false;
  Set<String> _known = {};

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _known = (p.getStringList('sat_known') ?? []).toSet());
      }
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
    final pro = ref.watch(premiumStateProvider);
    final rewarded = ref.watch(rewardedUnlocksProvider);
    final open = FreeTier.openCount('vocab', rewarded['vocab'] ?? 0, pro);
    final locked = FreeTier.lockedCount('vocab', rewarded['vocab'] ?? 0, pro);
    final w = satWords[_index];
    final isOpen = FreeTier.vocabOpen(_index, rewarded, pro);
    final knownPct = _known.length * 100 ~/ satWords.length;

    return NotebookBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  StickerChip(
                    text: locked == 0
                          ? l10n.allCardsOpen(satWords.length)
                          : l10n.freeOfTotal(open, satWords.length),
                    icon: Icons.style,
                  ),
                  const SizedBox(width: 8),
                  if (locked > 0)
                    StickerChip(
                      text: l10n.lockedCount(locked),
                      icon: Icons.lock,
                      color: AppColors.coral,
                    ),
                  const Spacer(),
                  StickerChip(text: '$knownPct%', icon: Icons.star),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: isOpen
                    ? InkWell(
                        onTap: () => setState(() => _flipped = !_flipped),
                        child: StickerCard(
                          tilt: -0.01,
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: _flipped
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Directionality(textDirection: TextDirection.ltr, child: Text(
                                        '${w.word} (${w.pos})',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      )),
                                      const SizedBox(height: 14),
                                      Directionality(textDirection: TextDirection.ltr, child: Text(
                                        w.definition,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )),
                                      const SizedBox(height: 14),
                                      Directionality(textDirection: TextDirection.ltr, child: Text(
                                        '"${w.sentence}"',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontStyle: FontStyle.italic,
                                          color: AppColors.inkSoft,
                                        ),
                                      )),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CapPencilArt(size: 110),
                                      const SizedBox(height: 12),
                                      Directionality(textDirection: TextDirection.ltr, child: Text(
                                        w.word,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 40,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      )),
                                      const SizedBox(height: 6),
                                      Directionality(textDirection: TextDirection.ltr, child: Text(w.pos,
                                          style: const TextStyle(
                                              fontSize: 16,
                                              color: AppColors.inkSoft))),
                                      const SizedBox(height: 16),
                                      StickerChip(
                                        text: l10n.tapToFlip,
                                        icon: Icons.touch_app,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      )
                    : StickerCard(
                        color: AppColors.violetSoft,
                        tilt: 0.01,
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lock,
                                  size: 64, color: AppColors.violet),
                              const SizedBox(height: 14),
                              Text(
                                l10n.vocabLockedTitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 18),
                              const RewardedButton(section: 'vocab'),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      context.push(AppRoutes.paywall),
                                  icon: const Icon(Icons.star),
                                  label: Text(l10n.proUnlockAll),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              if (isOpen)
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
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _index = (_index + 1) % satWords.length),
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(l10n.nextQuestion),
                  ),
                ),
              const SizedBox(height: 10),
              const RewardedButton(section: 'vocab'),
            ],
          ),
        ),
      ),
    );
  }
}
