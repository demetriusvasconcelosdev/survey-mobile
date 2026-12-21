class Poll {
  final String id, question;
  final List<String> answers;
  final bool voted;
  const Poll(this.id, this.question, this.answers, this.voted);
}

class Score {
  final String answer;
  final int count;
  final bool selected;
  const Score(this.answer, this.count, this.selected);
}

double fraction(Score score, List<Score> scores) {
  final total = scores.fold<int>(0, (sum, s) => sum + s.count);
  return total == 0 ? 0 : score.count / total;
}
