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
        (_) async => apiError(401, 'SOME_OTHER_ERROR'),
      );

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi('SOME_OTHER_ERROR'),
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

  group('chỉ gửi token tới đúng máy chủ', () {
    for (final url in [
      'http://khac.example/api/reminders',
      'https://test/api/reminders',
      'http://test:81/api/reminders',
    ]) {
      test('$url không mang token', () async {
        final adapter = FakeAdapter((_) async => ok(null));
        await build(adapter).get(url);

        expect(adapter.requests.single.authorization, isNull);
      });
    }

    test('URL tuyệt đối cùng máy chủ vẫn mang token', () async {
      final adapter = FakeAdapter((_) async => ok(null));
      await build(adapter).get('http://test:80/api/reminders');

      expect(adapter.requests.single.authorization, 'Bearer old');
    });

    for (final code in ['ACCESS_TOKEN_EXPIRED', 'ACCESS_TOKEN_INVALID']) {
      test('máy chủ khác trả $code thì không đụng phiên', () async {
        final adapter = FakeAdapter((_) async => apiError(401, code));

        await expectLater(
          build(adapter).get('http://khac.example/x'),
          throwsApi(code),
        );
        expect(adapter.requests, hasLength(1));
        expect(storage.tokens, oldTokens);
        expect(signedOut, 0);
      });
    }
  });

  group('phiên đổi hoặc mất giữa chừng', () {
    const otherTokens = AuthTokens(accessToken: 'b', refreshToken: 'r-b');

    test('không còn token lúc gửi lại thì đăng xuất, không gửi lại', () async {
      final adapter = FakeAdapter((_) async {
        storage.tokens = null;
        return apiError(401, 'ACCESS_TOKEN_EXPIRED');
      });

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi('ACCESS_TOKEN_EXPIRED'),
      );
      expect(adapter.requests, hasLength(1));
      expect(signedOut, 1);
    });

    test('401 về trễ sau khi đăng nhập tài khoản khác', () async {
      final adapter = FakeAdapter((_) async {
        storage.tokens = otherTokens;
        return apiError(401, 'ACCESS_TOKEN_EXPIRED');
      });

      await expectLater(
        build(adapter).post('/reminders', body: {'title': 'của A'}),
        throwsApi('ACCESS_TOKEN_EXPIRED'),
      );
      expect(adapter.requests, hasLength(1));
      expect(storage.tokens, otherTokens);
      expect(signedOut, 0);
    });

    test('đổi tài khoản trong lúc refresh thì không gửi lại', () async {
      final adapter = FakeAdapter((o) async {
        if (o.path != '/auth/refresh') {
          return apiError(401, 'ACCESS_TOKEN_EXPIRED');
        }
        storage.tokens = otherTokens;
        return ok(newPair);
      });

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi('ACCESS_TOKEN_EXPIRED'),
      );
      expect(adapter.sentTo('/reminders'), hasLength(1));
      expect(storage.tokens, otherTokens);
    });

    test('đổi tài khoản sau một lần refresh thì request cũ bị bỏ', () async {
      final slow = Completer<void>();
      final adapter = FakeAdapter((o) async {
        if (o.path == '/auth/refresh') return ok(newPair);
        if (o.headers['Authorization'] == 'Bearer new') return ok(o.path);
        if (o.path == '/settings') await slow.future;
        return apiError(401, 'ACCESS_TOKEN_EXPIRED');
      });
      final client = build(adapter);

      final lateRequest = expectLater(
        client.get('/settings'),
        throwsApi('ACCESS_TOKEN_EXPIRED'),
      );
      await client.get('/reminders');
      storage.tokens = otherTokens;
      slow.complete();
      await lateRequest;

      expect(adapter.sentTo('/settings'), hasLength(1));
    });
  });

  group('access token bị từ chối hẳn', () {
    for (final code in ['ACCESS_TOKEN_INVALID', 'ACCESS_TOKEN_MISSING']) {
      test('401 $code thì xóa token và đăng xuất', () async {
        final adapter = FakeAdapter((_) async => apiError(401, code));

        await expectLater(build(adapter).get('/reminders'), throwsApi(code));
        expect(adapter.sentTo('/auth/refresh'), isEmpty);
        expect(storage.tokens, isNull);
        expect(signedOut, 1);
      });
    }

    test('token mới vẫn bị từ chối thì cũng đăng xuất', () async {
      final adapter = FakeAdapter((o) async {
        if (o.path == '/auth/refresh') return ok(newPair);
        final fresh = o.headers['Authorization'] == 'Bearer new';
        return apiError(
          401,
          fresh ? 'ACCESS_TOKEN_INVALID' : 'ACCESS_TOKEN_EXPIRED',
        );
      });

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi('ACCESS_TOKEN_INVALID'),
      );
      expect(storage.tokens, isNull);
      expect(signedOut, 1);
    });

    test('phản hồi trễ của phiên cũ không đăng xuất phiên mới', () async {
      const otherTokens = AuthTokens(accessToken: 'b', refreshToken: 'r-b');
      final adapter = FakeAdapter((_) async {
        storage.tokens = otherTokens;
        return apiError(401, 'ACCESS_TOKEN_INVALID');
      });

      await expectLater(
        build(adapter).get('/reminders'),
        throwsApi('ACCESS_TOKEN_INVALID'),
      );
      expect(storage.tokens, otherTokens);
      expect(signedOut, 0);
    });
  });
}
