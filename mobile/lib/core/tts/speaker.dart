/// Đọc to tiếng Việt.
abstract interface class Speaker {
  Future<void> speak(String text);
  Future<void> stop();
}
