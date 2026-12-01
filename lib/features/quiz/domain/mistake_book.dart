import 'package:shared_preferences/shared_preferences.dart';

import '../data/sat_bank.dart';
import '../data/sat_model.dart';

/// Keeps the ids of questions answered wrongly until they are answered
/// correctly once (a simple review loop, stored on the device only).
class MistakeBook {
  static const _key = 'sat_wrong';

  /// Pure helper, easy to test: returns the new id list after an answer.
  static List<String> applyAnswer(List<String> ids, String id, bool correct) {
    final next = List<String>.from(ids)..remove(id);
    if (!correct) next.add(id);
    return next;
  }

  static Future<void> record(String id, bool correct) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key) ?? <String>[];
    await prefs.setStringList(_key, applyAnswer(ids, id, correct));
  }

  static Future<List<SatQuestion>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key) ?? <String>[];
    final byId = {for (final q in satBank) q.id: q};
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }
}
