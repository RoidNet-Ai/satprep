import 'package:flutter_test/flutter_test.dart';
import 'package:satprep/core/monetization/free_tier.dart';

void main() {
  test('section totals match the bank', () {
    expect(FreeTier.totalOf('reading'), 100);
    expect(FreeTier.totalOf('writing'), 100);
    expect(FreeTier.totalOf('algebra'), 100);
    expect(FreeTier.totalOf('advanced'), 82);
    expect(FreeTier.totalOf('data'), 91);
    expect(FreeTier.totalOf('geometry'), 92);
    expect(FreeTier.totalOf('vocab'), 120);
  });

  test('free is 35% per section, capped at 100', () {
    expect(FreeTier.freeCount('reading'), 35);
    expect(FreeTier.freeCount('writing'), 35);
    expect(FreeTier.freeCount('algebra'), 35);
    expect(FreeTier.freeCount('advanced'), 28);
    expect(FreeTier.freeCount('data'), 31);
    expect(FreeTier.freeCount('geometry'), 32);
    expect(FreeTier.freeCount('vocab'), 42);
  });

  test('rewarded +10 stacks and caps at section size', () {
    expect(FreeTier.openCount('advanced', 10, false), 38);
    expect(FreeTier.openCount('advanced', 100, false), 82);
    expect(FreeTier.lockedCount('algebra', 0, false), 65);
    expect(FreeTier.openCount('reading', 10, false), 45);
  });

  test('pro opens everything; module pool is open-only for free', () {
    expect(FreeTier.openCount('algebra', 0, true), 100);
    expect(FreeTier.openPool(const {}, false).length, 35 + 35 + 35 + 28 + 31 + 32);
    expect(FreeTier.openPool(const {}, true).length, 565);
  });

  test('vocab gating follows the same rule', () {
    expect(FreeTier.vocabOpen(41, const {}, false), isTrue);
    expect(FreeTier.vocabOpen(42, const {}, false), isFalse);
    expect(FreeTier.vocabOpen(50, const {'vocab': 10}, false), isTrue);
    expect(FreeTier.vocabOpen(119, const {}, true), isTrue);
  });
}
