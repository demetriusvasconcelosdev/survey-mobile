import '../domain/poll.dart';
import '../application/surveys.dart';

class Practice implements Surveys {
  final _votes = <String, String>{};
  static const _questions = {
    'release': 'Which release day works best?',
    'clinic': 'When should we hold the design clinic?',
  };
  static const _options = {
    'release': ['Tuesday', 'Wednesday', 'Thursday'],
    'clinic': ['Morning', 'Afternoon', 'Evening'],
  };
  @override
  Future<List<Poll>> list() async => [
    for (final e in _questions.entries)
      Poll(e.key, e.value, _options[e.key]!, _votes.containsKey(e.key)),
  ];
  @override
  Future<List<Score>> result(String id, {String? answer}) async {
    final options = _options[id];
    final choice = answer ?? _votes[id];
    if (options == null || choice == null || !options.contains(choice)) {
      throw ArgumentError('Invalid selection');
    }
    _votes[id] = choice;
    return [
      for (final (i, value) in options.indexed)
        Score(value, [6, 4, 2][i] + (choice == value ? 1 : 0), value == choice),
    ];
  }
}
