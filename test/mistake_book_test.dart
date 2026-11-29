import 'package:flutter_test/flutter_test.dart';
import 'package:satprep/features/quiz/domain/mistake_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a wrong answer is added once and removed when answered correctly', () {
    var ids = <String>[];
    ids = MistakeBook.applyAnswer(ids, 'sat001', false);
    ids = MistakeBook.applyAnswer(ids, 'sat001', false);
    expect(ids, ['sat001']);
    ids = MistakeBook.applyAnswer(ids, 'sat002', false);
    expect(ids, ['sat001', 'sat002']);
    ids = MistakeBook.applyAnswer(ids, 'sat001', true);
    expect(ids, ['sat002']);
  });

  test('record and load round-trip through preferences', () async {
    SharedPreferences.setMockInitialValues({});
    await MistakeBook.record('sat005', false);
    await MistakeBook.record('sat006', false);
    await MistakeBook.record('sat005', true);
    final m = await MistakeBook.load();
    expect(m.map((q) => q.id), ['sat006']);
  });
}
