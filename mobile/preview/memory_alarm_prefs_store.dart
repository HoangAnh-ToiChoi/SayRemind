import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_prefs_store.dart';

/// Cài đặt báo thức trong bộ nhớ cho bản xem thử và test.
class MemoryAlarmPrefsStore implements AlarmPrefsStore {
  MemoryAlarmPrefsStore([this.value = const AlarmPrefs()]);

  AlarmPrefs value;
  var failWrites = false;

  @override
  Future<AlarmPrefs> read() async => value;

  @override
  Future<void> write(AlarmPrefs prefs) async {
    if (failWrites) throw Exception('Không ghi được');
    value = prefs;
  }
}
