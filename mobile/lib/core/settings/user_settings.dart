final _timePattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

/// Cài đặt của người dùng, cùng các trường với `/settings` ở server.
class UserSettings {
  const UserSettings({
    required this.summaryHour,
    required this.summaryMinute,
    required this.summaryEnabled,
    required this.timezone,
  });

  /// Giống mặc định của server, dùng khi máy chưa tải được cài đặt.
  const UserSettings.defaults(String timezone)
    : this(
        summaryHour: 7,
        summaryMinute: 0,
        summaryEnabled: true,
        timezone: timezone,
      );

  /// Ném [FormatException] khi thiếu hoặc sai kiểu.
  factory UserSettings.fromJson(Map<Object?, Object?> json) {
    if (json
        case {
          'summary_time': final String time,
          'summary_enabled': final bool enabled,
          'timezone': final String timezone,
        }
        when _timePattern.hasMatch(time)) {
      return UserSettings(
        summaryHour: int.parse(time.substring(0, 2)),
        summaryMinute: int.parse(time.substring(3)),
        summaryEnabled: enabled,
        timezone: timezone,
      );
    }
    throw const FormatException('Cài đặt thiếu trường hoặc sai dạng');
  }

  final int summaryHour;
  final int summaryMinute;
  final bool summaryEnabled;

  /// Tên IANA server đang dùng để tính "hôm nay" và hiểu câu nói.
  final String timezone;

  /// "07:00"
  String get summaryTime => timeText(summaryHour, summaryMinute);

  static String timeText(int hour, int minute) =>
      '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}';

  Map<String, Object?> toJson() => {
    'summary_time': summaryTime,
    'summary_enabled': summaryEnabled,
    'timezone': timezone,
  };

  UserSettings copyWith({
    int? summaryHour,
    int? summaryMinute,
    bool? summaryEnabled,
    String? timezone,
  }) => UserSettings(
    summaryHour: summaryHour ?? this.summaryHour,
    summaryMinute: summaryMinute ?? this.summaryMinute,
    summaryEnabled: summaryEnabled ?? this.summaryEnabled,
    timezone: timezone ?? this.timezone,
  );

  @override
  bool operator ==(Object other) =>
      other is UserSettings &&
      other.summaryTime == summaryTime &&
      other.summaryEnabled == summaryEnabled &&
      other.timezone == timezone;

  @override
  int get hashCode => Object.hash(summaryTime, summaryEnabled, timezone);
}
