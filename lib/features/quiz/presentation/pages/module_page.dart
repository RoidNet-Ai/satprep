import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../../../core/ads/fullscreen_ads.dart';
import '../../../../core/monetization/free_tier.dart';
import '../../../../core/services/premium_service.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/notebook.dart';
import '../../data/sat_model.dart';
import '../../domain/sat_engine.dart';
import '../widgets/sat_runner.dart';

/// Timed two-stage module ("boss level" of the quest). Free users draw
/// from their open stations only; Pro draws from the whole bank. The
/// score band is an estimate, never an official prediction.
class ModulePage extends ConsumerStatefulWidget {
  const ModulePage({super.key});

  @override
  ConsumerState<ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends ConsumerState<ModulePage> {
  List<SatQuestion>? _stage1;
  List<SatQuestion>? _stage2;
  int? _score1;
  int? _score2;

  List<SatQuestion> _draw(bool hard, int size) {
    final pro = ref.read(premiumStateProvider);
    final rewarded = ref.read(rewardedUnlocksProvider);
    final pool = FreeTier.openPool(rewarded, pro)
        .where((q) => q.hard == hard)
        .toList()
      ..shuffle(Random());
    if (pool.length >= size) return pool.take(size).toList();
    final rest = FreeTier.openPool(rewarded, pro)
        .where((q) => !pool.contains(q))
        .toList()
      ..shuffle(Random());
    return [...pool, ...rest].take(size).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_stage1 != null) {
      return SafeArea(
        child: NotebookBackground(
          child: SatRunner(
            questions: _stage1!,
            showTimer: true,
            onDone: (s, t) => setState(() {
              _score1 = s;
              _stage1 = null;
              _stage2 = _draw(s * 100 / t >= 70, 9);
            }),
          ),
        ),
      );
    }
    if (_stage2 != null) {
      return SafeArea(
        child: NotebookBackground(
          child: SatRunner(
            questions: _stage2!,
            showTimer: true,
            onDone: (s, t) {
              setState(() {
                _score2 = s;
                _stage2 = null;
              });
              FullScreenAds.maybeShowInterstitial();
            },
          ),
        ),
      );
    }

    final done = _score1 != null && _score2 != null;
    return NotebookBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CapPencilArt(size: 170),
                const SizedBox(height: 18),
                if (done) ...[
                  StickerChip(text: l10n.scoreEstimate, icon: Icons.star),
                  const SizedBox(height: 12),
                  Text(
                    '${_score1! + _score2!} / 18',
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StickerCard(
                    color: AppColors.sunnySoft,
                    child: Text(
                      '${l10n.scoreEstimate}: ${SatEngine.scoreBand((_score1! + _score2!) / 18)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.scoreDisclaimer,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => setState(() {
                      _score1 = null;
                      _score2 = null;
                    }),
                    icon: const Icon(Icons.replay),
                    label: Text(l10n.retryModule),
                  ),
                ] else ...[
                  Text(
                    l10n.moduleTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.moduleSub,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ref.watch(premiumStateProvider)
                        ? l10n.modulePoolNotePro
                        : l10n.modulePoolNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () =>
                        setState(() => _stage1 = _draw(false, 9)),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l10n.startModule),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
