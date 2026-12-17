/// Model for SAT questions and vocab words.
enum SatSkill { reading, writing, algebra, advanced, data, geometry }

class SatQuestion {
  final String id;
  final SatSkill skill;
  final bool hard;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String solution; // worked solution, original

  const SatQuestion({
    required this.id,
    required this.skill,
    required this.hard,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.solution,
  });
}

class VocabWord {
  final String word;
  final String pos; // part of speech
  final String definition; // original wording
  final String sentence; // original context sentence
  const VocabWord(this.word, this.pos, this.definition, this.sentence);
}
