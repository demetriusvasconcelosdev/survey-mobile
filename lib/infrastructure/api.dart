import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/poll.dart';
import '../application/surveys.dart';

class Api implements Surveys {
  final String base, token;
  final http.Client client;
  Api(this.base, this.token, this.client);
  static Login login(String url, http.Client client) {
    final base = url.replaceFirst(RegExp(r'/+$'), '');
    return (String email, String password, {String? name}) async {
      final api = Api(base, '', client);
      final data = await api._request(
        name == null ? '/login' : '/signup',
        body: {
          'email': email,
          'password': password,
          if (name != null) ...{'name': name, 'passwordConfirmation': password},
        },
      );
      final token = data['accessToken'] as String;
      if (token.isEmpty) {
        throw const FormatException();
      }
      return Api(base, token, client);
    };
  }

  Future<dynamic> _request(String path, {Map<String, String>? body}) async {
    final request =
        http.Request(
            body == null
                ? 'GET'
                : token.isEmpty
                ? 'POST'
                : 'PUT',
            Uri.parse('$base$path'),
          )
          ..followRedirects = false
          ..headers.addAll({
            'content-type': 'application/json',
            if (token.isNotEmpty) 'x-access-token': token,
          });
    if (body != null) {
      request.body = jsonEncode(body);
    }
    final response = await client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 204) {
      return [];
    }
    if (token.isNotEmpty && [401, 403].contains(response.statusCode)) {
      throw Expired();
    }
    if (response.statusCode != 200) {
      throw const FormatException();
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  @override
  Future<List<Poll>> list() async {
    final polls = await _request('/surveys') as List;
    return [
      for (final p in polls)
        Poll(p['id'], p['question'], [
          for (final a in p['answers']) a['answer'] as String,
        ], p['didAnswer'] == true),
    ];
  }

  @override
  Future<List<Score>> result(String id, {String? answer}) async {
    final key = Uri.encodeComponent(id);
    final data = await _request(
      '/surveys/$key/results',
      body: answer == null ? null : {'answer': answer},
    );
    return [
      for (final a in data['answers'])
        Score(a['answer'], a['count'], a['isCurrentAccountAnswer'] == true),
    ];
  }
}
