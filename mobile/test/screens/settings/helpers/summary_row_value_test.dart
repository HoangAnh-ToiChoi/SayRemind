import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/screens/settings/helpers/summary_row_value.dart';

import '../../../helpers/fake_settings_service.dart';

void main() {
  test('giờ và bật hay tắt', () {
    final on = sampleUserSettings.copyWith(summaryHour: 6);

    expect(summaryRowValue(on, failed: false), '06:00 · đang bật');
    expect(
      summaryRowValue(on.copyWith(summaryEnabled: false), failed: false),
      '06:00 · đang tắt',
    );
  });

  test('chưa có dữ liệu: đang tải khác với lỗi', () {
    expect(summaryRowValue(null, failed: false), 'Đang tải…');
    expect(summaryRowValue(null, failed: true), 'Chưa tải được');
  });
}
