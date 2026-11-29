import 'dart:math';

import '../data/sat_bank.dart';
import '../data/sat_model.dart';

/// Pure logic for drills, the adaptive module and score bands.
class SatEngine {
  /// A drill round of up to [size] questions from one skill.
  static List<SatQuestion> drill(SatSkill skill, {int size = 10, int? seed}) {
    final pool = satBySkill(skill).toList()..shuffle(Random(seed));
    return pool.take(size).toList();
  }

  /// Module stage 1: mixed standard questions, like a first module.
  static List<SatQuestion> moduleStage1({int size = 9, int? seed}) {
    final pool =
        satBank.where((q) => !q.hard).toList()..shuffle(Random(seed));
    return pool.take(size).toList();
  }

  /// Module stage 2: routed harder or standard by stage-1 accuracy.
  static List<SatQuestion> moduleStage2(bool routedHard,
      {int size = 9, int? seed}) {
    final pool = satBank
        .where((q) => routedHard ? q.hard : !q.hard)
        .toList()
      ..shuffle(Random(seed));
    return pool.take(size).toList();
  }

  /// Rough score band from a module's fraction correct. An estimate only,
  /// not an official score prediction.
  static String scoreBand(double fraction) {
    if (fraction >= 0.9) return '1450-1600';
    if (fraction >= 0.75) return '1300-1450';
    if (fraction >= 0.6) return '1150-1300';
    if (fraction >= 0.45) return '1000-1150';
    return 'below 1000';
  }
}
