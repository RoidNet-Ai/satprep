import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether onboarding finished. The paywall shows once right after it.
class OnboardingState extends Notifier<bool> {
  static const _key = 'onboarding_done_v2';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
    state = true;
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingState, bool>(OnboardingState.new);

/// Extra items unlocked per section by rewarded ads (+10 each).
class RewardedUnlocksState extends Notifier<Map<String, int>> {
  static const _prefix = 'rewarded_';

  @override
  Map<String, int> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = {
      for (final k in prefs.getKeys())
        if (k.startsWith(_prefix))
          k.substring(_prefix.length): prefs.getInt(k) ?? 0,
    };
  }

  Future<void> add(String section, int count) async {
    final next = {...state, section: (state[section] ?? 0) + count};
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_prefix$section', next[section]!);
  }
}

final rewardedUnlocksProvider =
    NotifierProvider<RewardedUnlocksState, Map<String, int>>(
        RewardedUnlocksState.new);
