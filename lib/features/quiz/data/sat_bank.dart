import 'math_extra_questions.dart';
import 'math_questions.dart';
import 'rw_questions.dart';
import 'sat_model.dart';
import 'vocab_words.dart';

/// Full original bank: 200 Reading/Writing + 365 Math = 565 questions,
/// plus 120 vocabulary cards. All content was written for this app.
final List<SatQuestion> satBank = [
  ...satReadingWriting,
  ...satMath,
  ...satMathExtra,
];
final List<VocabWord> satWords = satVocab;

List<SatQuestion> satBySkill(SatSkill s) =>
    satBank.where((q) => q.skill == s).toList();
