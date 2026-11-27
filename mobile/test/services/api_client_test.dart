import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_storage.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';

import '../helpers/fake_adapter.dart';
import '../helpers/fake_auth_storage.dart';

const oldTokens = AuthTokens(accessToken: 'old', refreshToken: 'r-old');
const newPair = {'accessToken': 'new', 'refreshToken': 'r-new'};

Matcher throwsApi(String code) =>
    throwsA(isA<ApiException>().having((e) => e.code, 'code', code));

void main() {
  late FakeAuthStorage storage;
  late int signedOut;

  setUp(() {
    storage = FakeAuthStorage(oldTokens);
    signedOut = 0;
  });

  ApiClient build(FakeAdapter adapter) => ApiClient(
    storage: storage,
    onSignedOut: () => signedOut++,
    baseUrl: 'http://test/api',
    adapter: adapter,
  );

  /// Server giả: token cũ thì hết hạn, token mới thì trả đường dẫn.
  FakeAdapter expiringServer(FakeHandler onRefresh) => FakeAdapter((o) async {
    if (o.path == '/auth/refresh') return onRefresh(o);
    if (o.headers['Authorization'] == 'Bearer new') return ok(o.path);
    return apiError(401, 'ACCESS_TOKEN_EXPIRED');
  });

  group('gắn token', () {
    test('request thường có Authorization Bearer', () async {
      final adapter = FakeAdapter((_) async => ok({'x': 1}));
      final data = await build(adapter).get('/reminders');

      expect(data, {'x': 1});
      expect(adapter.requests.single.authorization, 'Bearer old');
    });

    test('chưa đăng nhập thì không gắn header', () async {
      storage.tokens = null;
      final adapter = FakeAdapter((_) async => ok(null));
      await build(adapter).get('/reminders');

      expect(adapter.requests.single.authorization, isNull);
    });

    test('đăng nhập Google không gửi token cũ', () async {
      final adapter = FakeAdapter((_) async => ok(null));
      await build(adapter).post('/auth/google', body: {'idToken': 'x'});

      expect(adapter.requests.single.authorization, isNull);
    });

    test('timeout đủ rộng cho server đang ngủ', () async {
      late RequestOptions sent;
      final adapter = FakeAdapter((o) async {
        sent = o;
        return ok(null);
      });
      await build(adapter).get('/reminders');

      expect(sent.connectTimeout, const Duration(seconds: 15));
      expect(sent.receiveTimeout, const Duration(seconds: 30));
    });
  });

  group('lỗi', () {
    test('lấy mã từ trường error kể cả khi code là số', () async {
      final adapter = FakeAdapter(
        (_) async => apiError(400, 'VALIDATION_ERROR', code: 400),
      );

      await expectLater(
        build(adapter).get('/reminders'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'VALIDATION_ERROR')
              .having((e) => e.message, 'message', 'lỗi VALIDATION_ERROR')
              .having((e) => e.statusCode, 'statusCode', 400),
        ),
      );
    });

    test('mất mạng thành NETWORK_ERROR', () async {
      final adapter = FakeAdapter((o) async => networkError(o));

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi(ApiException.networkCode),
      );
    });

    test('phản hồi không đúng dạng thành INVALID_RESPONSE', () async {
      final adapter = FakeAdapter(
        (_) async => ResponseBody.fromString('<html>', 200),
      );

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi(ApiException.invalidResponseCode),
      );
    });

    test('401 mã khác thì không refresh', () async {
      final adapter = FakeAdapter(
        (_) async => apiError(401, 'ACCESS_TOKEN_INVALID'),
      );

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi('ACCESS_TOKEN_INVALID'),
      );
      expect(adapter.sentTo('/auth/refresh'), isEmpty);
      expect(storage.tokens, oldTokens);
    });
  });

  group('refresh', () {
    test('thành công thì lưu cặp mới và gửi lại request', () async {
      final adapter = expiringServer((_) async => ok(newPair));
      final data = await build(adapter).get('/reminders');

      expect(data, '/reminders');
      final refresh = adapter.sentTo('/auth/refresh').single;
      expect(refresh.body, {'refreshToken': 'r-old'});
      expect(refresh.authorization, isNull);
      expect(adapter.sentTo('/reminders').map((r) => r.authorization), [
        'Bearer old',
        'Bearer new',
      ]);
      expect(storage.tokens?.accessToken, 'new');
      expect(storage.tokens?.refreshToken, 'r-new');
      expect(signedOut, 0);
    });

    test('nhận ra hết hạn qua error dù code là số', () async {
      final adapter = FakeAdapter((o) async {
        if (o.path == '/auth/refresh') return ok(newPair);
        if (o.headers['Authorization'] == 'Bearer new') return ok(o.path);
        return apiError(401, 'ACCESS_TOKEN_EXPIRED', code: 401);
      });

      expect(await build(adapter).get('/reminders'), '/reminders');
      expect(adapter.sentTo('/auth/refresh'), hasLength(1));
    });

    test('2 request song song chỉ refresh 1 lần', () async {
      final gate = Completer<void>();
      final adapter = expiringServer((_) async {
        await gate.future;
        return ok(newPair);
      });
      final client = build(adapter);

      final both = Future.wait([
        client.get('/reminders'),
        client.get('/settings'),
      ]);
      await pumpEventQueue();
      gate.complete();

      expect(await both, ['/reminders', '/settings']);
      expect(adapter.sentTo('/auth/refresh'), hasLength(1));
    });

    test('401 về trễ sau khi đã refresh thì chỉ gửi lại', () async {
      final slow = Completer<void>();
      final adapter = FakeAdapter((o) async {
        if (o.path == '/auth/refresh') return ok(newPair);
        if (o.headers['Authorization'] == 'Bearer new') return ok(o.path);
        if (o.path == '/settings') await slow.future;
        return apiError(401, 'ACCESS_TOKEN_EXPIRED');
      });
      final client = build(adapter);

      final lateRequest = client.get('/settings');
      await client.get('/reminders');
      slow.complete();

      expect(await lateRequest, '/settings');
      expect(adapter.sentTo('/auth/refresh'), hasLength(1));
    });

    test('gửi lại vẫn 401 thì dừng, không lặp', () async {
      final adapter = FakeAdapter(
        (o) async => o.path == '/auth/refresh'
            ? ok(newPair)
            : apiError(401, 'ACCESS_TOKEN_EXPIRED'),
      );

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi('ACCESS_TOKEN_EXPIRED'),
      );
      expect(adapter.sentTo('/auth/refresh'), hasLength(1));
      expect(adapter.sentTo('/reminders'), hasLength(2));
    });

    test('refresh 401 thì xóa token và báo đăng xuất đúng 1 lần', () async {
      final gate = Completer<void>();
      final adapter = expiringServer((_) async {
        await gate.future;
        return apiError(401, 'REFRESH_TOKEN_INVALID');
      });
      final client = build(adapter);

      final first = expectLater(
        client.get('/reminders'),
        throwsApi('REFRESH_TOKEN_INVALID'),
      );
      final second = expectLater(
        client.get('/settings'),
        throwsApi('REFRESH_TOKEN_INVALID'),
      );
      await pumpEventQueue();
      gate.complete();
      await Future.wait([first, second]);

      expect(storage.tokens, isNull);
      expect(storage.clearCount, 1);
      expect(signedOut, 1);
    });

    test('refresh lỗi mạng thì giữ token', () async {
      final adapter = expiringServer((o) async => networkError(o));

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi(ApiException.networkCode),
      );
      expect(storage.tokens, oldTokens);
      expect(signedOut, 0);
    });

    for (final status in [429, 500, 502]) {
      test('refresh $status thì giữ token', () async {
        final adapter = expiringServer(
          (_) async => apiError(status, 'SERVER_BUSY'),
        );

        await expectLater(
          build(adapter).get('/reminders'),
          throwsApi('SERVER_BUSY'),
        );
        expect(storage.tokens, oldTokens);
        expect(signedOut, 0);
      });
    }

    test('refresh lỗi mạng xong lần sau vẫn thử lại được', () async {
      var online = false;
      final adapter = expiringServer(
        (o) async => online ? ok(newPair) : networkError(o),
      );
      final client = build(adapter);

      await expectLater(
        client.get('/reminders'),
        throwsApi(ApiException.networkCode),
      );
      online = true;

      expect(await client.get('/reminders'), '/reminders');
      expect(adapter.sentTo('/auth/refresh'), hasLength(2));
    });

    test('refresh trả dữ liệu hỏng thì giữ token', () async {
      final adapter = expiringServer((_) async => ok({'accessToken': 'new'}));

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi(ApiException.invalidResponseCode),
      );
      expect(storage.tokens, oldTokens);
      expect(signedOut, 0);
    });

    test('đăng xuất trong lúc đang refresh thì không lưu token mới', () async {
      final adapter = FakeAdapter((o) async {
        if (o.path != '/auth/refresh') {
          return apiError(401, 'ACCESS_TOKEN_EXPIRED');
        }
        storage.tokens = null;
        return ok(newPair);
      });

      await expectLater(
        build(adapter).get('/reminders'),
        throwsA(isA<ApiException>()),
      );
      expect(storage.tokens, isNull);
    });
  });
}
