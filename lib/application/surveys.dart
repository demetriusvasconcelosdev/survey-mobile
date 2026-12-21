import '../domain/poll.dart';

abstract interface class Surveys {
  Future<List<Poll>> list();
  Future<List<Score>> result(String id, {String? answer});
}

class Expired implements Exception {}

typedef Login =
    Future<Surveys> Function(String email, String password, {String? name});
