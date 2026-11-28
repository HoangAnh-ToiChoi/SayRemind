/// Thông báo thường trên máy (không kêu chuông báo thức).
abstract interface class LocalNotifier {
  Future<void> show({
    required int id,
    required String title,
    required String body,
  });

  Future<void> cancelAll();
}
