import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/screens/voice/helpers/fallback_entry.dart';
import 'package:sayremind/services/api_exception.dart';

void main() {
  ApiException error(String code, int status) =>
      ApiException(message: 'lỗi $code', code: code, statusCode: status);

  test('AI lỗi, hết lượt, mất mạng có banner riêng và giữ câu nói', () {
    final entries = [
      fallbackEntry('mai họp', error('AI_UNAVAILABLE', 502)),
      fallbackEntry('mai họp', error('AI_QUOTA_EXCEEDED', 429)),
      fallbackEntry('mai họp', ApiException.network),
    ];

    expect(entries.map((e) => e.text), everyElement('mai họp'));
    expect(entries.map((e) => e.notice?.title), [
      'Trợ lý AI đang lỗi',
      'Hết lượt AI hôm nay',
      'Không có mạng',
    ]);
  });

  test('lỗi khác dùng câu của máy chủ', () {
    final entry = fallbackEntry('a', error('TOO_MANY_REQUESTS', 429));

    expect(entry.notice?.title, 'AI chưa xử lý được');
    expect(entry.notice?.message, startsWith('lỗi TOO_MANY_REQUESTS'));
  });

  test('máy không nhận giọng nói: form trống kèm lý do', () {
    expect(speechUnavailableEntry.text, isEmpty);
    expect(speechUnavailableEntry.notice, isNotNull);
  });
}
