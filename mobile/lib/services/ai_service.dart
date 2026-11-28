import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'api_exception.dart';

/// Đề xuất của AI, chưa lưu gì. [payload] khác nhau theo [action].
class AiProposal {
  const AiProposal({required this.action, required this.payload});

  final String action;
  final Map<Object?, Object?> payload;
}

final aiServiceProvider = Provider<AiService>(
  (ref) => ApiAiService(ref.watch(apiClientProvider)),
);

abstract interface class AiService {
  Future<AiProposal> command(String text, String timezone);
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
}
