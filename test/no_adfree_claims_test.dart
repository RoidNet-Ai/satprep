import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guard: no ad-free / ad-removal claims in strings, store text or fastlane.
void main() {
  test('no ad-free claims anywhere user-facing', () {
    final pattern = RegExp(
      r'ad[- ]?free|ads[- ]free|remove ads|removes ads|without ads|no ads|hide the banner|remove the banner|sin anuncios|sin publicidad|quitar anuncios|eliminar anuncios|reklams\u0131z|reklam yok|tanpa iklan|bebas iklan|hapus iklan|\u0628\u062f\u0648\u0646 \u0625\u0639\u0644\u0627\u0646\u0627\u062a|\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0625\u0639\u0644\u0627\u0646\u0627\u062a|\u0628\u063a\u06cc\u0631 \u0627\u0634\u062a\u06c1\u0627\u0631|\u092c\u093f\u0928\u093e \u0935\u093f\u091c\u094d\u091e\u093e\u092a\u0928|\u0935\u093f\u091c\u094d\u091e\u093e\u092a\u0928 \u0939\u091f\u093e',
      caseSensitive: false,
    );
    final hits = <String>[];
    for (final dir in ['lib/l10n', 'store', 'fastlane']) {
      final d = Directory(dir);
      if (!d.existsSync()) continue;
      for (final f in d.listSync(recursive: true).whereType<File>()) {
        if (f.path.endsWith('.dart') && f.path.contains('app_localizations')) {
          continue;
        }
        String text;
        try {
          text = f.readAsStringSync().replaceAll('adFree', 'proFeatures');
        } catch (_) {
          continue;
        }
        if (pattern.hasMatch(text)) hits.add(f.path);
      }
    }
    final readme = File('README.md');
    if (readme.existsSync() && pattern.hasMatch(readme.readAsStringSync())) {
      hits.add('README.md');
    }
    expect(hits, isEmpty);
  });
}
