import 'package:flutter_test/flutter_test.dart';
import 'package:satprep/core/monetization/free_tier.dart';

void main() {
  test('section totals match the bank', () {
    expect(FreeTier.totalOf('algebra'), 61);
    expect(FreeTier.totalOf('advanced'), 25);
    expect(FreeTier.totalOf('data'), 55);
    expect(FreeTier.totalOf('geometry'), 61);
    expect(FreeTier.totalOf('vocab'), 60);
  });

  test('free is 35% per section, capped at 100', () {
    expect(FreeTier.freeCount('algebra'), 21);
    expect(FreeTier.freeCount('advanced'), 8);
    expect(FreeTier.freeCount('data'), 19);
    expect(FreeTier.freeCount('geometry'), 21);
    expect(FreeTier.freeCount('vocab'), 21);
  });

  test('rewarded +10 stacks and caps at section size', () {
    expect(FreeTier.openCount('advanced', 10, false), 18);
    expect(FreeTier.openCount('advanced', 100, false), 25);
    expect(FreeTier.lockedCount('algebra', 0, false), 40);
  });

  test('pro opens everything; module pool is open-only for free', () {
    expect(FreeTier.openCount('algebra', 0, true), 61);
    expect(FreeTier.openPool(const {}, false).length, 21 + 8 + 19 + 21);
    expect(FreeTier.openPool(const {}, true).length, 202);
  });

  test('vocab gating follows the same rule', () {
    expect(FreeTier.vocabOpen(20, const {}, false), isTrue);
    expect(FreeTier.vocabOpen(21, const {}, false), isFalse);
    expect(FreeTier.vocabOpen(30, const {'vocab': 10}, false), isTrue);
    expect(FreeTier.vocabOpen(59, const {}, true), isTrue);
  });
}
