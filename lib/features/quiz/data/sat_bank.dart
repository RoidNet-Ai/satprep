import 'math_questions.dart';
import 'sat_model.dart';
import 'vocab_words.dart';

final List<SatQuestion> satBank = satMath;
final List<VocabWord> satWords = satVocab;

List<SatQuestion> satBySkill(SatSkill s) =>
    satBank.where((q) => q.skill == s).toList();
