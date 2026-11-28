import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

import '../recurrence/wall_clock.dart';

const defaultTimezone = 'Asia/Ho_Chi_Minh';

/// Múi giờ IANA dùng để hiện và nhập giờ. main() ghi đè bằng múi giờ máy.
final timezoneProvider = Provider<String>((ref) => defaultTimezone);

final wallClockProvider = Provider<WallClock>(
  (ref) => WallClock(ref.watch(timezoneProvider)),
);

/// Không đọc được hoặc tên lạ thì dùng giờ Việt Nam.
Future<String> readDeviceTimezone() async {
  try {
    final name = (await FlutterTimezone.getLocalTimezone()).identifier;
    return WallClock.isKnown(name) ? name : defaultTimezone;
  } on PlatformException catch (error) {
    debugPrint('Không đọc được múi giờ máy: ${error.code}');
    return defaultTimezone;
  }
}
