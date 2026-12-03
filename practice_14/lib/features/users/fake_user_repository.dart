import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});
  final bool fail;
  final Duration delay;
  final _users = [
    for (final (id, name) in [(1, 'Alice'), (2, 'Dana')])
      User.fromJson(
        User.draft(
          name: name,
          username: name.toLowerCase(),
          email: '${name.toLowerCase()}@example.com',
        ).toJson()..['id'] = id,
      ),
  ];
  Future<void> _ready() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _ready();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _ready();
    return _users.firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _ready();
    final user = User.fromJson(draft.toJson()..['id'] = _users.last.id + 1);
    _users.add(user);
    return user;
  }
}
