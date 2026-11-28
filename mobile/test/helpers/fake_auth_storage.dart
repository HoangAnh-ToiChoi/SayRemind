import 'package:sayremind/core/auth_storage/auth_storage.dart';

class FakeAuthStorage implements AuthStorage {
  FakeAuthStorage([this.tokens]);

  AuthTokens? tokens;
  int clearCount = 0;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<void> save(AuthTokens value) async => tokens = value;

  @override
  Future<void> clear() async {
    clearCount++;
    tokens = null;
  }

  String? _owner;

  @override
  Future<String?> readOwner() async => _owner;

  @override
  Future<void> saveOwner(String userId) async => _owner = userId;

  @override
  Future<void> clearOwner() async => _owner = null;

  PendingCleanup pending = PendingCleanup.none;

  DateTime? attemptAt;

  @override
  Future<PendingCleanup> readPending() async => pending;

  @override
  Future<DateTime?> readAttemptAt() async =>
      pending == PendingCleanup.deleteAttempt ? attemptAt : null;

  @override
  Future<void> savePending(PendingCleanup value, {DateTime? at}) async {
    pending = value;
    attemptAt = at;
  }
}
