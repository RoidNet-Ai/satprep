import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:satprep/core/config/iap_config.dart';

/// Owner rules guard: Latin digits only, Syrian WhatsApp button only
/// (never a number as text, never a Turkish number), approved WhatsApp
/// message, no College Board logo/affiliation claim.
void main() {
  final libFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') || f.path.endsWith('.arb'))
      .toList();

  test('no Arabic-Indic digits in lib or ARB', () {
    final re = RegExp(r'[٠-٩۰-۹]');
    final hits = [
      for (final f in libFiles)
        if (re.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(hits, isEmpty);
  });

  test('no Turkish number and no phone number rendered as text', () {
    final hits = <String>[];
    for (final f in libFiles) {
      final s = f.readAsStringSync();
      if (s.contains('+90') || s.contains('9055')) hits.add('${f.path}: +90');
      if (s.contains('contactPhone') || s.contains("'tel:")) {
        hits.add('${f.path}: phone-as-text');
      }
    }
    expect(hits, isEmpty);
  });

  test('WhatsApp message is the approved development-intent text', () {
    final s = File('lib/core/config/app_config.dart').readAsStringSync();
    expect(s, contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات'));
    expect(s, contains('custom app development services'));
    expect(s, isNot(contains('ملاحظات تطبيق')));
  });

  test('non-affiliation disclaimer exists in every locale', () {
    for (final loc in ['en', 'ar', 'es']) {
      final s = File('lib/l10n/app_$loc.arb').readAsStringSync();
      expect(s, contains('College Board'), reason: loc);
    }
  });

  test('Apple offer ids are clean, burned discount ids never on iOS', () {
    final ios = IAPConfig.storeIdsFor(isIOS: true);
    expect(ios, contains('com.roidnet.satprep.pro_yearly_offer'));
    expect(ios, contains('com.roidnet.satprep.pro_lifetime_offer'));
    expect(
      ios.where((id) => id.contains('discount')),
      isEmpty,
      reason: 'burned Apple discount identifiers must never be requested',
    );
    expect(
      IAPConfig.storeIdFor(IAPConfig.discountYearlyId, isIOS: true),
      'com.roidnet.satprep.pro_yearly_offer',
    );
    expect(
      IAPConfig.storeIdFor(IAPConfig.discountLifetimeId, isIOS: true),
      'com.roidnet.satprep.pro_lifetime_offer',
    );
    // Google Play keeps its discount identifiers unchanged.
    final android = IAPConfig.storeIdsFor(isIOS: false);
    expect(android, contains('pro_yearly_discount:yearly-discount'));
    expect(
      android,
      contains('com.roidnet.satprep.pro_lifetime_discount'),
    );
    expect(android.where((id) => id.contains('offer')), isEmpty);
  });

  test('closing first paywall shows offer, closing offer goes home', () {
    final s = File(
      'lib/features/premium/presentation/pages/paywall_page.dart',
    ).readAsStringSync();
    expect(s, contains("context.go('\${AppRoutes.paywall}?offer=discount')"));
    expect(s, contains('context.go(AppRoutes.home)'));
    expect(s, contains('IAPConfig.discountIds'));
  });
}
