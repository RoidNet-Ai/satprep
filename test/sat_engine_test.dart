import 'package:flutter_test/flutter_test.dart';
import 'package:satprep/features/quiz/data/sat_bank.dart';
import 'package:satprep/features/quiz/data/sat_model.dart';
import 'package:satprep/features/quiz/domain/sat_engine.dart';

void main() {
  group('bank', () {
    test('has 565 well formed questions', () {
      expect(satBank.length, 565);
      for (final q in satBank) {
        expect(q.options.length, 4, reason: q.id);
        expect(q.answerIndex, inInclusiveRange(0, 3), reason: q.id);
        expect(q.solution.trim().isNotEmpty, isTrue, reason: q.id);
        expect(q.solution.contains('...'), isFalse, reason: q.id);
      }
      expect(satBank.map((q) => q.id).toSet().length, satBank.length);
    });

    test('has 120 vocab words with contexts', () {
      expect(satWords.length, 120);
      for (final w in satWords) {
        expect(w.definition.trim().isNotEmpty, isTrue, reason: w.word);
        expect(w.sentence.trim().isNotEmpty, isTrue, reason: w.word);
      }
      expect(satWords.map((w) => w.word).toSet().length, satWords.length);
    });

    test('skill counts', () {
      expect(satBySkill(SatSkill.reading).length, 100);
      expect(satBySkill(SatSkill.writing).length, 100);
      expect(satBySkill(SatSkill.algebra).length, 100);
      expect(satBySkill(SatSkill.advanced).length, 82);
      expect(satBySkill(SatSkill.data).length, 91);
      expect(satBySkill(SatSkill.geometry).length, 92);
    });
  });

  group('SatEngine', () {
    test('drill returns 10 from the skill', () {
      final r = SatEngine.drill(SatSkill.algebra, seed: 1);
      expect(r.length, 10);
      expect(r.every((q) => q.skill == SatSkill.algebra), isTrue);
    });

    test('module stage routing', () {
      final s1 = SatEngine.moduleStage1(seed: 1);
      expect(s1.length, 9);
      expect(s1.every((q) => !q.hard), isTrue);
      final hard2 = SatEngine.moduleStage2(true, seed: 1);
      expect(hard2.length, 9);
      expect(hard2.every((q) => q.hard), isTrue);
      final std2 = SatEngine.moduleStage2(false, seed: 1);
      expect(std2.every((q) => !q.hard), isTrue);
    });

    test('score bands are ordered', () {
      expect(SatEngine.scoreBand(0.95), '1450-1600');
      expect(SatEngine.scoreBand(0.8), '1300-1450');
      expect(SatEngine.scoreBand(0.65), '1150-1300');
      expect(SatEngine.scoreBand(0.5), '1000-1150');
      expect(SatEngine.scoreBand(0.2), 'below 1000');
    });
  });
}
