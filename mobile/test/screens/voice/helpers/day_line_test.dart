import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/screens/voice/helpers/day_line.dart';

void main() {
  final today = DateTime.utc(2026, 11, 28, 23, 30);

  test('hôm nay và ngày mai vẫn kèm thứ, ngày', () {
    expect(dayLine(DateTime.utc(2026, 11, 28, 1), today), 'Hôm nay · T7 28/11');
    expect(
      dayLine(DateTime.utc(2026, 11, 29, 0, 5), today),
      'Ngày mai · CN 29/11',
    );
  });

  test('xa hơn hoặc đã qua thì chỉ ghi thứ, ngày; khác năm ghi đủ', () {
    expect(dayLine(DateTime.utc(2026, 12, 3), today), 'T5 03/12');
    expect(dayLine(DateTime.utc(2026, 11, 27), today), 'T6 27/11');
    expect(dayLine(DateTime.utc(2027, 1, 3), today), 'CN 03/01/2027');
  });
}
