import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

const _tick = Duration(seconds: 15);

/// Giờ hiện tại; test ghi đè để đứng yên.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Giờ hiện tại, tự cập nhật để đếm ngược và nhóm lịch không bị cũ.
final nowProvider = NotifierProvider.autoDispose<NowNotifier, DateTime>(
  NowNotifier.new,
);

class NowNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    final timer = Timer.periodic(_tick, (_) => state = clock());
    ref.onDispose(timer.cancel);
    return clock();
  }
}
