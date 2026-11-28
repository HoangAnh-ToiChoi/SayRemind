import 'package:sayremind/core/notifications/local_notifier.dart';

/// Chỉ ghi lại thông báo, không hiện gì.
class FakeLocalNotifier implements LocalNotifier {
  final List<String> shown = [];
  final List<int> shownIds = [];
  var cancels = 0;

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
  Future<void> cancelAll() async => cancels++;
}
