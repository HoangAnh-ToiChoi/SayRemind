import 'dart:async';

import 'package:sayremind/core/notifications/local_notifier.dart';

typedef ScheduledNotice = ({
  String title,
  String body,
  DateTime at,
  String payload,
});

/// Chỉ ghi lại thông báo, không hiện gì.
class FakeLocalNotifier implements LocalNotifier {
  final List<String> shown = [];
  final List<int> shownIds = [];

  /// Thông báo đang chờ tới giờ, theo mã.
  final Map<int, ScheduledNotice> scheduled = {};
  var cancels = 0;

  final _taps = StreamController<String>.broadcast();

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    shownIds.add(id);
    shown.add('$title: $body');
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  }) async {
    scheduled[id] = (title: title, body: body, at: at, payload: payload);
  }

  @override
  Future<Set<int>> pendingIds() async => scheduled.keys.toSet();

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);

  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled.clear();
  }

  /// Người dùng chạm vào thông báo.
  void tap(String payload) => _taps.add(payload);

  @override
  Stream<String> get taps => _taps.stream;
}
