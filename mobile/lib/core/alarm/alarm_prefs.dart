/// Cách báo thức báo.
enum AlarmStyle {
  ringAndVibrate,
  ringOnly,
  vibrateOnly;

  /// Chỉ rung thì máy phải im: không chuông, không đọc to.
  bool get rings => this != vibrateOnly;
  bool get vibrates => this != ringOnly;
}

/// Âm báo thức: chuông mặc định của máy, hoặc bản sao một âm người dùng chọn.
class AlarmSound {
  /// Đi theo chuông báo thức mặc định của máy, kể cả khi máy đổi sau này.
  const AlarmSound.system() : title = null, path = null, sourceUri = null;

  const AlarmSound.custom({
    required String this.title,
    required String this.path,
    required String this.sourceUri,
  });

  /// Thiếu trường nào cũng coi như chuông mặc định.
  factory AlarmSound.fromJson(Object? json) {
    if (json case {
      'title': final String title,
      'path': final String path,
      'uri': final String uri,
    }) {
      return AlarmSound.custom(title: title, path: path, sourceUri: uri);
    }
    return const AlarmSound.system();
  }

  final String? title;

  /// Bản sao trong bộ nhớ riêng của app: gói `alarm` không phát được
  /// `content://`.
  final String? path;

  /// Địa chỉ gốc, chỉ để bộ chọn của máy đánh dấu đúng âm đang dùng.
  final String? sourceUri;

  bool get isSystem => path == null;

  Map<String, Object?>? toJson() =>
      isSystem ? null : {'title': title, 'path': path, 'uri': sourceUri};

  @override
  bool operator ==(Object other) =>
      other is AlarmSound &&
      other.title == title &&
      other.path == path &&
      other.sourceUri == sourceUri;

  @override
  int get hashCode => Object.hash(title, path, sourceUri);
}

/// Cài đặt báo thức của riêng máy này, không gửi lên server.
class AlarmPrefs {
  const AlarmPrefs({
    this.sound = const AlarmSound.system(),
    this.style = AlarmStyle.ringAndVibrate,
  });

  factory AlarmPrefs.fromJson(Map<Object?, Object?> json) => AlarmPrefs(
    sound: AlarmSound.fromJson(json['sound']),
    style:
        AlarmStyle.values.asNameMap()[json['style']] ??
        AlarmStyle.ringAndVibrate,
  );

  final AlarmSound sound;
  final AlarmStyle style;

  AlarmPrefs copyWith({AlarmSound? sound, AlarmStyle? style}) =>
      AlarmPrefs(sound: sound ?? this.sound, style: style ?? this.style);

  Map<String, Object?> toJson() => {
    'sound': sound.toJson(),
    'style': style.name,
  };

  @override
  bool operator ==(Object other) =>
      other is AlarmPrefs && other.sound == sound && other.style == style;

  @override
  int get hashCode => Object.hash(sound, style);
}
