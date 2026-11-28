import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/profile/profile_providers.dart';
import 'package:sayremind/core/profile/user_profile.dart';
import 'package:sayremind/core/session/local_data_wiper.dart';
import 'package:sayremind/screens/login/providers/login_provider.dart';

import '../../../preview/memory_profile_store.dart';
import '../../helpers/fake_google_auth.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const an = UserProfile(fullName: 'An', email: 'an@example.com');

  late MemoryProfileStore store;
  late FakeAuthService auth;

  setUp(() {
    store = MemoryProfileStore();
    auth = FakeAuthService();
  });

  ProviderContainer build({AuthStatus status = AuthStatus.signedIn}) =>
      testContainer(
        service: FakeReminderService(),
        status: status,
        auth: auth,
        profile: store,
      );

  Future<UserProfile?> read(ProviderContainer container) {
    final alive = container.listen(userProfileProvider, (_, _) {});
    addTearDown(alive.close);
    return container.read(userProfileProvider.future);
  }

  test('đăng nhập thì cất hồ sơ server trả về', () async {
    auth.profile = an;
    final container = build(status: AuthStatus.signedOut);
    final alive = container.listen(loginProvider, (_, _) {});
    addTearDown(alive.close);

    await container.read(loginProvider.notifier).signIn();

    expect(store.value, an);
    expect(container.read(authStatusProvider), AuthStatus.signedIn);
  });

  test('đã cất rồi thì không hỏi server: dùng được lúc mất mạng', () async {
    store.value = an;

    expect(await read(build()), an);
    expect(auth.meCalls, 0);
  });

  test('máy đăng nhập từ bản cũ: hỏi server một lần rồi cất', () async {
    auth.profile = an;

    expect(await read(build()), an);
    expect(store.value, an);
    expect(auth.meCalls, 1);
  });

  test('chưa đăng nhập thì không đọc, không hỏi', () async {
    store.value = an;

    expect(await read(build(status: AuthStatus.signedOut)), isNull);
    expect(auth.meCalls, 0);
  });

  test('dọn máy xóa cả hồ sơ', () async {
    store.value = an;

    await build().read(localDataWiperProvider)();

    expect(store.value, isNull);
  });

  test('đăng xuất giữa lúc đang hỏi thì không ghi lại hồ sơ', () async {
    final gate = Completer<void>();
    auth
      ..profile = an
      ..meGate = gate.future;
    final container = build();
    final alive = container.listen(userProfileProvider, (_, _) {});
    addTearDown(alive.close);
    await pumpEventQueue();

    await container.read(localDataWiperProvider)();
    gate.complete();
    await pumpEventQueue();

    expect(store.value, isNull);
  });
}
