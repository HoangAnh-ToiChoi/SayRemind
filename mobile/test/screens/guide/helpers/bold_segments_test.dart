import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/screens/guide/helpers/bold_segments.dart';

void main() {
  test('đoạn giữa hai dấu ** thì đậm', () {
    expect(boldSegments('Bấm **Xong** khi đã làm'), [
      ('Bấm ', false),
      ('Xong', true),
      (' khi đã làm', false),
    ]);
  });

  test('đậm ở đầu câu và chữ không có đậm', () {
    expect(boldSegments('**Ô lớn** là'), [('Ô lớn', true), (' là', false)]);
    expect(boldSegments('thường'), [('thường', false)]);
  });
}
