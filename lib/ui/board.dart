import 'package:material_ui/material_ui.dart';
import '../domain/poll.dart';
import '../application/surveys.dart';

class Board extends StatefulWidget {
  final Surveys session;
  final VoidCallback expired;
  const Board(this.session, this.expired, {super.key});
  @override
  State<Board> createState() => _BoardState();
}

class _BoardState extends State<Board> {
  List<Poll> polls = [];
  Poll? current;
  List<Score>? scores;
  bool busy = false, failed = false;
  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      await action();
    } on Expired {
      if (mounted) {
        widget.expired();
      }
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  void reload() => run(() async {
    current = null;
    scores = null;
    polls = await widget.session.list();
  });
  void open(Poll poll, {String? answer}) => run(() async {
    final result = poll.voted || answer != null
        ? await widget.session.result(poll.id, answer: answer)
        : null;
    current = poll;
    scores = result;
  });
  @override
  Widget build(BuildContext context) {
    final poll = current;
    if (busy) {
      return const LinearProgressIndicator();
    }
    if (failed) {
      return Column(
        children: [
          const Text('Could not load surveys.'),
          TextButton(onPressed: reload, child: const Text('Retry')),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          poll?.question ?? 'Team surveys',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        if (poll == null) ...[
          if (polls.isEmpty) const Text('No surveys available.'),
          for (final p in polls)
            Card(
              child: ListTile(
                title: Text(p.question),
                subtitle: Text(p.voted ? 'View results' : 'Vote'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(p),
              ),
            ),
          TextButton(onPressed: reload, child: const Text('Refresh')),
        ] else ...[
          if (scores == null) ...[
            const Text('Tap an option to cast your vote.'),
            for (final answer in poll.answers)
              FilledButton.tonal(
                onPressed: () => open(poll, answer: answer),
                child: Text(answer),
              ),
          ] else ...[
            for (final score in scores!)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${score.answer} · ${score.count} votes${score.selected ? " · Your vote" : ""}',
                    ),
                    LinearProgressIndicator(
                      value: fraction(score, scores!),
                      minHeight: 8,
                    ),
                  ],
                ),
              ),
            OutlinedButton(
              onPressed: () => setState(() => scores = null),
              child: const Text('Change vote'),
            ),
          ],
          TextButton(onPressed: reload, child: const Text('All surveys')),
        ],
      ],
    );
  }
}
