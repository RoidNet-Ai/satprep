import 'dart:math';

import '../../features/quiz/data/sat_bank.dart';
import '../../features/quiz/data/sat_model.dart';

/// Free-tier rule (owner rule): 35% of every section is free, capped at
/// 100 open items per section, whichever limit comes first. Sections are
/// Reading, Writing, the four math skills, and the vocabulary deck. The free set is the
/// first items of the section in bank order, so it is deterministic.
/// A rewarded ad unlocks 10 more in that section, stackable up to the
/// section size. Pro unlocks everything. Explanations are always free.
class FreeTier {
  FreeTier._();

  static const double freeFraction = 0.35;
  static const int freeCap = 100;
  static const int rewardedStep = 10;

  /// Section keys in quest-map order.
  static const List<String> sections = [
    'reading',
    'writing',
    'algebra',
    'advanced',
    'data',
    'geometry',
    'vocab',
  ];

  static SatSkill? skillOf(String section) => switch (section) {
        'reading' => SatSkill.reading,
        'writing' => SatSkill.writing,
        'algebra' => SatSkill.algebra,
        'advanced' => SatSkill.advanced,
        'data' => SatSkill.data,
        'geometry' => SatSkill.geometry,
        _ => null,
      };

  static int totalOf(String section) {
    final skill = skillOf(section);
    return skill == null ? satWords.length : satBySkill(skill).length;
  }

  /// How many items of [section] are free before rewarded unlocks.
  static int freeCount(String section) =>
      min((totalOf(section) * freeFraction).floor(), freeCap);

  /// How many are open now: free + rewarded, capped at the section size.
  static int openCount(String section, int rewardedExtra, bool pro) {
    final total = totalOf(section);
    if (pro) return total;
    return min(total, freeCount(section) + rewardedExtra);
  }

  static int lockedCount(String section, int rewardedExtra, bool pro) =>
      totalOf(section) - openCount(section, rewardedExtra, pro);

  /// Open questions of a section, in bank order.
  static List<SatQuestion> openQuestions(
      String section, Map<String, int> rewarded, bool pro) {
    final skill = skillOf(section);
    if (skill == null) return const [];
    final all = satBySkill(skill);
    return all.take(openCount(section, rewarded[section] ?? 0, pro)).toList();
  }

  /// Every open question across sections (module pool).
  static List<SatQuestion> openPool(Map<String, int> rewarded, bool pro) => [
        for (final s in sections)
          if (skillOf(s) != null) ...openQuestions(s, rewarded, pro),
      ];

  /// True when vocab index [index] is open for this user.
  static bool vocabOpen(int index, Map<String, int> rewarded, bool pro) =>
      index < openCount('vocab', rewarded['vocab'] ?? 0, pro);
}
