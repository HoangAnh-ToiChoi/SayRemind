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

  @override
  Future<PendingCleanup> readPending() async {
    final raw = await _storage.read(key: pendingKey);
    return PendingCleanup.values.asNameMap()[raw] ?? PendingCleanup.none;
  }

  @override
  Future<void> savePending(PendingCleanup value) => value == PendingCleanup.none
      ? _storage.delete(key: pendingKey)
      : _storage.write(key: pendingKey, value: value.name);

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
