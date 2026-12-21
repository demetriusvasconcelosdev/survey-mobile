import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:survey_mobile/infrastructure/api.dart';

Future<void> main() async {
  final url = Platform.environment['SURVEY_API']!;
  if (!['127.0.0.1', 'localhost'].contains(Uri.parse(url).host)) {
    throw ArgumentError('Use a disposable local API');
  }
  final client = http.Client();
  try {
    final login = Api.login(url, client);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final email = 'smoke$stamp@example.org';
    const password = 'temporary local example';
    await login(email, password, name: 'Sample');
    final api = await login(email, password);
    final poll = (await api.list()).first;
    await api.result(poll.id, answer: poll.answers.first);
    await api.result(poll.id, answer: poll.answers.last);
    final saved = await api.result(poll.id);
    if (saved.singleWhere((v) => v.selected).answer != poll.answers.last) {
      throw StateError('Vote mismatch');
    }
    stdout.writeln('Registration, login and vote replacement passed.');
  } finally {
    client.close();
  }
}
