import 'package:sayremind/services/ai_service.dart';

class FakeAiService implements AiService {
  FakeAiService([this.proposal = answerProposal]);

  AiProposal proposal;

  /// Khác null thì mọi lời gọi ném lỗi này.
  Exception? failure;

  /// Khác null thì lời gọi chờ nó xong mới trả lời.
  Future<void>? gate;

  /// Các câu đã gửi, kèm múi giờ.
  final List<(String, String)> sent = [];

  DailySummary daily = const DailySummary(
    text: 'Hôm nay bạn không có lịch nào.',
  );

  /// Múi giờ của từng lần xin tóm tắt.
  final List<String> summaryTimezones = [];

  @override
  Future<DailySummary> summary(String timezone) async {
    summaryTimezones.add(timezone);
    // Giữ giá trị lúc gọi: test đổi [failure] sau đó không ảnh hưởng
    final error = failure;
    await gate;
    if (error != null) throw error;
    return daily;
  }

  @override
  Future<AiProposal> command(String text, String timezone) async {
    sent.add((text, timezone));
    await gate;
    final error = failure;
    if (error != null) throw error;
    return proposal;
  }
}

const answerProposal = AiProposal(
  action: 'answer',
  payload: {'text': 'Hôm nay bạn có 2 lịch.'},
);

/// 15:00 ngày mai giờ Việt Nam, so với testNow.
const createProposal = AiProposal(
  action: 'create',
  payload: {
    'title': 'Đi nha sĩ',
    'remind_at': '2026-11-29T15:00:00+07:00',
    'repeat': 'none',
  },
);

const pastProposal = AiProposal(
  action: 'create',
  payload: {
    'title': 'Đi nha sĩ',
    'remind_at': '2026-11-28T09:00:00+07:00',
    'repeat': 'none',
  },
);

AiProposal updateProposal(String id, [Map<String, Object?>? changes]) =>
    AiProposal(
      action: 'update',
      payload: {
        'id': id,
        ...changes ?? {'remind_at': '2026-11-30T16:00:00+07:00'},
      },
    );

AiProposal deleteProposal(String id) =>
    AiProposal(action: 'delete', payload: {'id': id});
