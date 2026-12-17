import 'package:flutter_test/flutter_test.dart';
import 'package:satprep/features/quiz/data/sat_bank.dart';
import 'package:satprep/features/quiz/data/sat_model.dart';

/// Bank quality gate: counts per section, no duplicates, every question
/// has 4 distinct options, a valid answer, and a real explanation.
/// Reading/Writing must stay balanced with Math like the digital SAT
/// (54 Reading/Writing vs 44 Math per test), never math-only again.
void main() {
  test('balanced sections: Reading/Writing and Math both substantial', () {
    final rw = satBySkill(SatSkill.reading).length +
        satBySkill(SatSkill.writing).length;
    final math = satBank.length - rw;
    expect(rw, 200);
    expect(math, 365);
    expect(rw / satBank.length, greaterThan(0.3),
        reason: 'Reading/Writing share fell too low');
  });

  test('no duplicate ids or question texts', () {
    expect(satBank.map((q) => q.id).toSet().length, satBank.length);
    final texts =
        satBank.map((q) => q.question.trim().toLowerCase()).toSet();
    expect(texts.length, satBank.length, reason: 'duplicate question text');
  });

  test('every question is well formed with a step explanation', () {
    for (final q in satBank) {
      expect(q.options.length, 4, reason: q.id);
      expect(q.options.toSet().length, 4, reason: '${q.id} duplicate option');
      expect(q.answerIndex, inInclusiveRange(0, 3), reason: q.id);
      expect(q.question.trim().length, greaterThan(15), reason: q.id);
      expect(q.solution.trim().length, greaterThan(30),
          reason: '${q.id} explanation too thin');
      expect(q.solution.contains('...'), isFalse, reason: q.id);
    }
  });

  test('hard questions exist in every section for module routing', () {
    for (final skill in SatSkill.values) {
      final pool = satBySkill(skill);
      expect(pool.where((q) => q.hard).length, greaterThanOrEqualTo(10),
          reason: '$skill needs hard questions');
      expect(pool.where((q) => !q.hard).length, greaterThanOrEqualTo(30),
          reason: '$skill needs standard questions');
    }
  });

  test('vocab cards are unique and complete', () {
    expect(satWords.length, 120);
    expect(satWords.map((w) => w.word).toSet().length, 120);
    for (final w in satWords) {
      expect(w.definition.trim().isNotEmpty, isTrue, reason: w.word);
      expect(w.sentence.toLowerCase().contains(w.word.split(' ').first),
          isTrue,
          reason: '${w.word} not used in its sentence');
    }
  });
}
