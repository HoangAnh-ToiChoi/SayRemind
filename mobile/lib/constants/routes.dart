/// Mọi đường dẫn của app (docs/design/designSystem.md, "Danh sách màn").
/// Thẻ xác nhận là sheet trên [voice] nên không có route riêng.
abstract final class Routes {
  static const home = '/';
  static const login = '/login';
  static const permissions = '/permissions';
  static const guide = '/guide';
  static const voice = '/voice';
  static const reminderNew = '/reminder/new';
  static const reminderDetail = '/reminder/:id';
  static const alarm = '/alarm/:id';
  static const summary = '/summary';
  static const settings = '/settings';
  static const alarmCheck = '/settings/alarm-check';

  /// Tiền tố chung của mọi màn báo thức.
  static const alarmPrefix = '/alarm/';

  static String reminderEdit(String id) =>
      '/reminder/${Uri.encodeComponent(id)}';

  static String alarmFor(String id) => '$alarmPrefix${Uri.encodeComponent(id)}';
}
