import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/notifications/plugin_local_notifier.dart';

void main() {
  // Tên lịch nằm trong chữ thông báo: màn khóa có bảo vệ phải giấu đi
  test('thông báo lỡ hẹn và tóm tắt sáng để riêng tư trên màn khóa', () {
    for (final details in [missedDetails, summaryDetails('Nha sĩ')]) {
      expect(details.android?.visibility, NotificationVisibility.private);
    }
  });
}
