import 'dart:math';

import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

bool _zonesLoaded = false;

// Nạp bảng múi giờ một lần, ở lần dùng đầu tiên. Không đặt trong assert:
// bản release bỏ hết assert
void _loadZones() {
  if (_zonesLoaded) return;
  tz_data.initializeTimeZones();
  _zonesLoaded = true;
}

/// Đổi qua lại giữa mốc thời gian thật và giờ treo tường của một múi giờ.
/// Giờ treo tường được biểu diễn bằng DateTime UTC để cộng trừ không dính DST.
class WallClock {
  WallClock(String timezone) : _location = _find(timezone);

  /// Tên múi giờ IANA có trong bảng hay không.
  static bool isKnown(String timezone) {
    _loadZones();
    return tz.timeZoneDatabase.locations.containsKey(timezone);
  }

  final tz.Location _location;

  /// Tên IANA của múi giờ này.
  String get timezone => _location.name;

  static tz.Location _find(String timezone) {
    _loadZones();
    return tz.getLocation(timezone);
  }

  /// Giờ treo tường tại [instant], bỏ phần lẻ dưới một giây.
  DateTime wallTimeOf(DateTime instant) {
    final ms = _floorToSecond(instant.millisecondsSinceEpoch);
    return DateTime.fromMillisecondsSinceEpoch(ms + _offsetMs(ms), isUtc: true);
  }

  /// Giờ mơ hồ (lùi giờ) lấy lần đầu; giờ không tồn tại (nhảy giờ, ví dụ
  /// 02:30) thì dời lên giờ hợp lệ kế tiếp (03:30).
  DateTime toUtc(DateTime wallTime) {
    final wall = wallTime.millisecondsSinceEpoch;
    const day = Duration.millisecondsPerDay;
    // Thử độ lệch của một ngày trước và sau để đúng quanh đợt đổi giờ
    final candidates = [
      wall - _offsetMs(wall - day),
      wall - _offsetMs(wall + day),
    ];
    final valid = candidates.where((ms) => ms + _offsetMs(ms) == wall);
    return DateTime.fromMillisecondsSinceEpoch(
      valid.isEmpty ? candidates.reduce(max) : valid.reduce(min),
      isUtc: true,
    );
  }

  int _offsetMs(int instantMs) =>
      _location.timeZone(instantMs).offset.inMilliseconds;

  static int _floorToSecond(int ms) => ms - ms % Duration.millisecondsPerSecond;
}
