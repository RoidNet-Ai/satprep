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
      expect(counts[i] / n, inInclusiveRange(0.18, 0.32),
          reason: 'slot $i has ${counts[i]} of $n: $counts');
    }
  });
}
