import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Reads every ARB file straight from disk and compares it with app_en.arb,
/// so a missing key can never hide behind the English fallback.
Map<String, dynamic> _load(File f) =>
    json.decode(f.readAsStringSync()) as Map<String, dynamic>;

Set<String> _placeholders(String s) =>
    RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

void main() {
  final dir = Directory('lib/l10n');
  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final en = _load(files.firstWhere((f) => f.path.endsWith('app_en.arb')));
  final keys = en.keys.where((k) => !k.startsWith('@')).toList();

  test('English template has keys', () => expect(keys, isNotEmpty));

  for (final f in files) {
    final name = f.path.split('/').last;
    if (name == 'app_en.arb') continue;
    test('$name has every key, non-empty, same placeholders', () {
      final m = _load(f);
      final missing = <String>[];
      final bad = <String>[];
      for (final k in keys) {
        final v = m[k];
        if (v is! String || v.trim().isEmpty) {
          missing.add(k);
        } else if (!_placeholders(v).containsAll(_placeholders(en[k] as String)) ||
            !_placeholders(en[k] as String).containsAll(_placeholders(v))) {
          bad.add(k);
        }
      }
      expect(missing, isEmpty, reason: '$name is missing keys');
      expect(bad, isEmpty, reason: '$name placeholder mismatch');
    });
  }
}
