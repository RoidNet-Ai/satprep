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
  final files =
      dir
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
        } else if (!_placeholders(v)
                .containsAll(_placeholders(en[k] as String)) ||
            !_placeholders(en[k] as String).containsAll(_placeholders(v))) {
          bad.add(k);
        }
      }
      expect(missing, isEmpty, reason: '$name is missing keys');
      expect(bad, isEmpty, reason: '$name placeholder mismatch');
    });
  }

  test('no leftover text from other apps or the template', () {
    final own = RegExp(r"appNameEn = '([^']*)'")
        .firstMatch(File('lib/core/config/app_config.dart').readAsStringSync())!
        .group(1)!
        .toLowerCase();
    final banned =
        <String>[
          'CDL',
          'FMCSA',
          'DMV',
          'Hanuman',
          'Bhagavad',
          'Quran',
          'SAT Prep',
          'UPSC Prelims Prep',
          'NEET MCQ Practice',
          'SSC CGL Maths',
          'NCERT Notes',
          'Tes IQ',
          'Speed Reading Trainer',
          'Chess Puzzles',
          'GK Quiz',
          'Mortgage & Loan',
          'SIP EMI FD',
          'English Urdu',
          'Bahasa Inggris',
        ].where((b) {
          final l = b.toLowerCase();
          return !own.contains(l) && !l.contains(own);
        }).toList();
    final hits = <String>[];
    for (final f in files) {
      final text = f.readAsStringSync();
      for (final b in banned) {
        final re = RegExp(
          r'\b' + RegExp.escape(b) + r'\b',
          caseSensitive: true,
        );
        if (re.hasMatch(text)) hits.add('${f.path.split('/').last}: $b');
      }
    }
    expect(hits, isEmpty);
  });
}
