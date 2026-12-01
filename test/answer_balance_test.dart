import 'package:flutter_test/flutter_test.dart';
import 'package:satprep/features/quiz/data/sat_bank.dart';

void main() {
  test('correct answer slot is spread across A/B/C/D', () {
    final counts = List<int>.filled(4, 0);
    for (final q in satBank) {
      counts[q.answerIndex]++;
    }
    final n = satBank.length;
    for (var i = 0; i < 4; i++) {
      expect(
        counts[i] / n,
        inInclusiveRange(0.18, 0.32),
        reason: 'slot $i has ${counts[i]} of $n: $counts',
      );
    }
  });

  test('correct answer is not the longest option too often', () {
    var longest = 0;
    for (final q in satBank) {
      final lens = q.options.map((o) => o.length).toList();
      final max = lens.reduce((a, b) => a > b ? a : b);
      if (lens[q.answerIndex] == max &&
          lens.where((l) => l == max).length == 1) {
        longest++;
      }
    }
    expect(
      longest / satBank.length,
      lessThan(0.45),
      reason: 'longest option is correct in \$longest of \${satBank.length}',
    );
  });
}
