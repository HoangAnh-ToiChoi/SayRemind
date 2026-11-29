import 'package:flutter/foundation.dart';

/// Một giọng đọc có sẵn trong máy.
@immutable
class TtsVoice {
  const TtsVoice({required this.name, required this.locale});

  /// Tên mã do máy đặt, người dùng không đọc hiểu được.
  final String name;
  final String locale;

  Map<String, String> toJson() => {'name': name, 'locale': locale};

  /// null: không đọc ra giọng, coi như dùng giọng mặc định.
  static TtsVoice? fromJson(Object? json) {
    if (json case {'name': final String name, 'locale': final String locale}
        when name.isNotEmpty) {
      return TtsVoice(name: name, locale: locale);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is TtsVoice && other.name == name && other.locale == locale;

  @override
  int get hashCode => Object.hash(name, locale);
}

/// Lọc danh sách máy trả về. Chỉ giữ giọng đọc được khi mất mạng và đã tải,
/// vì báo thức mà chờ mạng thì im.
List<TtsVoice> vietnameseVoices(Object? raw) {
  if (raw is! List) return const [];
  return [
      for (final item in raw)
        if (_offline(item)) ?TtsVoice.fromJson(item),
    ].where((voice) => voice.locale.toLowerCase().startsWith('vi')).toList()
    ..sort((a, b) => a.name.compareTo(b.name));
}

bool _offline(Object? item) =>
    item is Map &&
    item['network_required'] != '1' &&
    !'${item['features']}'.contains('notInstalled');
