import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../../../../core/ads/fullscreen_ads.dart';
import '../../../../core/ads/native_ad_tile.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/monetization/free_tier.dart';
import '../../../../core/services/premium_service.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/notebook.dart';
import '../../../../core/widgets/rewarded_button.dart';
import '../../data/sat_model.dart';
import '../../domain/mistake_book.dart';
import '../widgets/sat_runner.dart';

/// The Score Quest map: a winding campus path of skill stations.
/// Each station shows open/free and locked counts; a rewarded video
/// entry (+10) is visible before the free quota runs out, and locked
/// content leads to the paywall. This layout is satprep's own: no
/// generic list of identical cards.
class DrillsPage extends ConsumerStatefulWidget {
  const DrillsPage({super.key});

  @override
  ConsumerState<DrillsPage> createState() => _DrillsPageState();
}

class _DrillsPageState extends ConsumerState<DrillsPage> {
  List<SatQuestion>? _round;
  List<SatQuestion> _mistakes = const [];

  @override
  void initState() {
    super.initState();
    _loadMistakes();
  }

  Future<void> _loadMistakes() async {
    final m = await MistakeBook.load();
    if (mounted) setState(() => _mistakes = m);
  }

  String _skillLabel(AppLocalizations l10n, String section) =>
      switch (section) {
        'reading' => l10n.skillReading,
        'writing' => l10n.skillWriting,
        'algebra' => l10n.skillAlgebra,
        'advanced' => l10n.skillAdvanced,
        'data' => l10n.skillData,
        'geometry' => l10n.skillGeometry,
        _ => l10n.tabVocab,
      };

  IconData _icon(String section) => switch (section) {
        'reading' => Icons.menu_book,
        'writing' => Icons.edit_note,
        'algebra' => Icons.functions,
        'advanced' => Icons.superscript,
        'data' => Icons.bar_chart,
        'geometry' => Icons.change_history,
        _ => Icons.style,
      };

  Color _stationColor(int i) => const [
        AppColors.violet,
        AppColors.coral,
        AppColors.sky,
        AppColors.mint,
        AppColors.sunny,
      ][i % 5];

  void _startStation(String section) {
    final pro = ref.read(premiumStateProvider);
    final rewarded = ref.read(rewardedUnlocksProvider);
    final open = FreeTier.openQuestions(section, rewarded, pro);
    if (open.isEmpty) {
      context.push(AppRoutes.paywall);
      return;
    }
    final round = open.toList()..shuffle(Random());
    setState(() => _round = round.take(10).toList());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pro = ref.watch(premiumStateProvider);
    final rewarded = ref.watch(rewardedUnlocksProvider);

    if (_round != null) {
      return SafeArea(
        child: NotebookBackground(
          child: SatRunner(
            questions: _round!,
            onDone: (s, t) {
              setState(() => _round = null);
              _loadMistakes();
              // Natural break: after a finished round only.
              FullScreenAds.maybeShowInterstitial();
            },
          ),
        ),
      );
    }

    final mathSections = FreeTier.sections.where((s) => s != 'vocab').toList(); // Reading, Writing, then Math stations

    return NotebookBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StickerChip(text: l10n.todaysMission, icon: Icons.flag),
                      const SizedBox(height: 10),
                      Text(
                        l10n.questTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.questSub,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const CapPencilArt(size: 104),
              ],
            ),
            const SizedBox(height: 14),
            StickerCard(
              color: AppColors.sunnySoft,
              tilt: -0.01,
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: AppColors.violet, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.missionSub,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            // Winding path of stations, alternating sides like a map.
            for (var i = 0; i < mathSections.length; i++) ...[
              _Station(
                index: i,
                title: _skillLabel(l10n, mathSections[i]),
                icon: _icon(mathSections[i]),
                color: _stationColor(i),
                open: FreeTier.openCount(
                    mathSections[i], rewarded[mathSections[i]] ?? 0, pro),
                total: FreeTier.totalOf(mathSections[i]),
                locked: FreeTier.lockedCount(
                    mathSections[i], rewarded[mathSections[i]] ?? 0, pro),
                l10n: l10n,
                onStart: () => _startStation(mathSections[i]),
                onLocked: () => context.push(AppRoutes.paywall),
                section: mathSections[i],
              ),
              if (i == 1) ...[
                const SizedBox(height: 14),
                const NativeAdTile(),
              ],
              const SizedBox(height: 14),
            ],
            // Mistakes review station.
            StickerCard(
              tilt: 0.008,
              onTap: _mistakes.isEmpty
                  ? null
                  : () => setState(
                      () => _round = _mistakes.reversed.take(10).toList()),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.coral,
                    child: Icon(Icons.replay, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.reviewMistakes,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          _mistakes.isEmpty
                              ? l10n.mistakesEmpty
                              : '${_mistakes.length} ${l10n.questionsCount}',
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (!pro)
              StickerCard(
                color: AppColors.violet,
                onTap: () => context.push(AppRoutes.paywall),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: AppColors.sunny, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.proUnlockAll,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Text(
              l10n.disclaimer,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class _Station extends StatelessWidget {
  const _Station({
    required this.index,
    required this.title,
    required this.icon,
    required this.color,
    required this.open,
    required this.total,
    required this.locked,
    required this.l10n,
    required this.onStart,
    required this.onLocked,
    required this.section,
  });

  final int index;
  final String title;
  final IconData icon;
  final Color color;
  final int open;
  final int total;
  final int locked;
  final AppLocalizations l10n;
  final VoidCallback onStart;
  final VoidCallback onLocked;
  final String section;

  @override
  Widget build(BuildContext context) {
    final leftSide = index.isEven;
    return Padding(
      // Alternate the station side so the list reads as a winding path.
      padding: EdgeInsets.only(left: leftSide ? 0 : 34, right: leftSide ? 34 : 0),
      child: StickerCard(
        tilt: leftSide ? -0.01 : 0.01,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: 2.2),
                  ),
                  child: Icon(
                    icon,
                    color: color == AppColors.sunny
                        ? AppColors.ink
                        : Colors.white,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        locked == 0
                            ? l10n.allOpenCount(total)
                            : '${l10n.freeOfTotal(open, total)} · ${l10n.lockedCount(locked)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                StickerChip(text: '${index + 1}', icon: Icons.star),
              ],
            ),
            const SizedBox(height: 12),
            // Progress path dots: open share of the station.
            Row(
              children: [
                for (var d = 0; d < 10; d++)
                  Expanded(
                    child: Container(
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: total > 0 && d < (open * 10 / total).round()
                            ? AppColors.sunny
                            : AppColors.violetSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.ink, width: 1),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l10n.startStation),
                  ),
                ),
                if (locked > 0) ...[
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: onLocked,
                    icon: const Icon(Icons.lock, size: 18),
                    label: Text('$locked'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            RewardedButton(section: section),
          ],
        ),
      ),
    );
  }
}
