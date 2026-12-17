import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:satprep/l10n/app_localizations.dart';

import '../ads/rewarded_ad.dart';
import '../monetization/free_tier.dart';
import '../services/premium_service.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// "Watch a video, open +10" entry for one section. Visible before the
/// free quota is exhausted (quest map, locked cards). Hidden for Pro and
/// when the section is already fully open. If no video is ready (no
/// AdMob record yet, no fill, offline) it says so plainly and unlocks
/// nothing.
class RewardedButton extends ConsumerStatefulWidget {
  const RewardedButton({super.key, required this.section});
  final String section;

  @override
  ConsumerState<RewardedButton> createState() => _RewardedButtonState();
}

class _RewardedButtonState extends ConsumerState<RewardedButton> {
  bool _busy = false;

  Future<void> _watch() async {
    if (_busy) return;
    setState(() => _busy = true);
    final earned = await ref.read(rewardedAdRunnerProvider)();
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context)!;
    if (earned) {
      await ref
          .read(rewardedUnlocksProvider.notifier)
          .add(widget.section, FreeTier.rewardedStep);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.unlockedPlus10)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adNotReady)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pro = ref.watch(premiumStateProvider);
    final rewarded = ref.watch(rewardedUnlocksProvider);
    final locked =
        FreeTier.lockedCount(widget.section, rewarded[widget.section] ?? 0, pro);
    if (pro || locked <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _watch,
        icon: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.play_circle_fill, color: AppColors.violet),
        label: Text('${l10n.watchAdPlus10} · ${l10n.watchAdSub}'),
      ),
    );
  }
}
