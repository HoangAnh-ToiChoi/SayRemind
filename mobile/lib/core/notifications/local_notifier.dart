/// Thông báo thường trên máy (không kêu chuông báo thức).
abstract interface class LocalNotifier {
  Future<void> show({
    required int id,
    required String title,
    required String body,
  });

  /// Hẹn một thông báo tóm tắt lúc [at]; cùng mã thì thay cái cũ.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  });

  /// Mã các thông báo đang chờ tới giờ.
  Future<Set<int>> pendingIds();
  Future<void> cancel(int id);
  Future<void> cancelAll();

  /// `payload` của thông báo người dùng chạm vào, kể cả cái đã mở app lên.
  Stream<String> get taps;
}
