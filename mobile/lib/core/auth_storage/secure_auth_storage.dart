import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_storage.dart';

class SecureAuthStorage implements AuthStorage {
  const SecureAuthStorage([this._storage = const FlutterSecureStorage()]);

  static const storageKey = 'auth_tokens';
  static const ownerKey = 'data_owner';
  static const pendingKey = 'pending_cleanup';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthTokens?> read() async {
    final raw = await _storage.read(key: storageKey);
    return raw == null ? null : _decode(raw);
  }

  // Cất cả cặp vào một khóa để không bao giờ lệch access mới với refresh cũ
  @override
  Future<void> save(AuthTokens tokens) => _storage.write(
    key: storageKey,
    value: jsonEncode({
      'accessToken': tokens.accessToken,
      'refreshToken': tokens.refreshToken,
    }),
  );

  @override
  Future<void> clear() => _storage.delete(key: storageKey);

  @override
  Future<String?> readOwner() => _storage.read(key: ownerKey);

  @override
  Future<void> saveOwner(String userId) =>
      _storage.write(key: ownerKey, value: userId);

  @override
  Future<void> clearOwner() => _storage.delete(key: ownerKey);

  // Cờ và giờ nằm chung một giá trị "tên@mili giây" để không bao giờ lệch nhau
  @override
  Future<PendingCleanup> readPending() async {
    final name = (await _readPendingParts()).first;
    return PendingCleanup.values.asNameMap()[name] ?? PendingCleanup.none;
  }

  @override
  Future<DateTime?> readAttemptAt() async {
    final parts = await _readPendingParts();
    if (parts.first != PendingCleanup.deleteAttempt.name) return null;
    final millis = int.tryParse(parts.last);
    return millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  @override
  Future<void> savePending(PendingCleanup value, {DateTime? at}) {
    if (value == PendingCleanup.none) return _storage.delete(key: pendingKey);
    final timed = value == PendingCleanup.deleteAttempt && at != null;
    return _storage.write(
      key: pendingKey,
      value: timed ? '${value.name}@${at.millisecondsSinceEpoch}' : value.name,
    );
  }

  Future<List<String>> _readPendingParts() async =>
      (await _storage.read(key: pendingKey) ?? '').split('@');

  /// Dữ liệu hỏng coi như chưa đăng nhập: đăng nhập lại sẽ ghi đè.
  AuthTokens? _decode(String raw) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json case {
      'accessToken': final String access,
      'refreshToken': final String refresh,
    }) {
      return AuthTokens(accessToken: access, refreshToken: refresh);
    }
    return null;
  }
}
