import 'package:flutter_test/flutter_test.dart';
import 'package:survey_mobile/infrastructure/demo.dart';
import 'package:survey_mobile/infrastructure/api.dart';
import 'package:survey_mobile/application/surveys.dart';
import 'package:survey_mobile/main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('a change replaces the previous ballot', () async {
    final demo = Practice();
    final poll = (await demo.list()).first;
    for (final option in poll.answers) {
      final scores = await demo.result(poll.id, answer: option);
      expect(scores.singleWhere((s) => s.selected).answer, option);
      expect(scores.fold<int>(0, (sum, s) => sum + s.count), 13);
    }
    expect((await demo.list()).first.voted, isTrue);
  });
  test('expired access is distinct from connectivity errors', () async {
    final session = Api(
      'https://example.org/api',
      'test',
      MockClient((req) async {
        expect(req.headers['x-access-token'], 'test');
        return http.Response('', 403);
      }),
    );
    await expectLater(session.list(), throwsA(isA<Expired>()));
  });
  testWidgets('guest completes and revises a survey', (tester) async {
    await tester.pumpWidget(const Pulse());
    for (final label in [
      'Try the demo',
      'Vote',
      'Tuesday',
      'Change vote',
      'Thursday',
      'All surveys',
      'View results',
    ]) {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
    }
    expect(
      find.textContaining('Thursday · 3 votes · Your vote'),
      findsOneWidget,
    );
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Try the demo'), findsOneWidget);
  });
}
