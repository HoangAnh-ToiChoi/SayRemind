import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'api_exception.dart';

/// Đề xuất của AI, chưa lưu gì. [payload] khác nhau theo [action].
class AiProposal {
  const AiProposal({required this.action, required this.payload});

  final String action;
  final Map<Object?, Object?> payload;
}

/// Một việc trong ngày; [time] là UTC.
typedef SummaryItem = ({String id, String title, DateTime time});

class DailySummary {
  const DailySummary({required this.text, this.items = const []});

  final String text;
  final List<SummaryItem> items;
}

final aiServiceProvider = Provider<AiService>(
  (ref) => ApiAiService(ref.watch(apiClientProvider)),
);

abstract interface class AiService {
  Future<AiProposal> command(String text, String timezone);

  /// Tóm tắt lịch hôm nay theo [timezone].
  Future<DailySummary> summary(String timezone);
}

class ApiAiService implements AiService {
  ApiAiService(this._client);

  final ApiClient _client;

  @override
  Future<AiProposal> command(String text, String timezone) async {
    final data = await _client.post(
      '/ai/command',
      body: {'text': text, 'timezone': timezone},
    );
    if (data case {
      'action': final String action,
      'payload': final Map<Object?, Object?> payload,
    }) {
      return AiProposal(action: action, payload: payload);
    }
    throw ApiException.invalidResponse;
  }

  @override
  Future<DailySummary> summary(String timezone) async {
    final data = await _client.post(
      '/ai/summary',
      body: {'timezone': timezone},
    );
    if (data case {
      'text': final String text,
      'items': final List<Object?> items,
    }) {
      return DailySummary(text: text, items: items.map(_item).toList());
    }
    throw ApiException.invalidResponse;
  }

  SummaryItem _item(Object? data) {
    if (data case {
      'id': final String id,
      'title': final String title,
      'time': final String time,
    }) {
      final at = DateTime.tryParse(time);
      if (at != null) return (id: id, title: title, time: at.toUtc());
    }
    throw ApiException.invalidResponse;
  }
}
