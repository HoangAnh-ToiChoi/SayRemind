import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_sound_device.dart';

const _names = ['Rạng đông', 'Chuông gió', 'Tiếng chim buổi sáng'];

/// Bộ chọn giả: mỗi lần mở trả âm kế tiếp, hết thì về mặc định của máy.
class FakeAlarmSoundDevice implements AlarmSoundDevice {
  var _picks = 0;

  /// Test đặt để quyết định lần chọn tới trả gì (hoặc ném lỗi).
  Future<AlarmSound?> Function()? next;

  var defaultPlayable = true;
  final Set<String> playable = {};

  /// Giả lập kênh gọi sang máy bị hỏng.
  var broken = false;

  /// Danh sách giữ lại của lần dọn gần nhất.
  Set<String>? kept;

  @override
  Future<AlarmSound?> pick(AlarmSound current) async {
    final scripted = next;
    if (scripted != null) return scripted();
    final index = _picks++ % (_names.length + 1);
    if (index == _names.length) return const AlarmSound.system();
    final path = '/preview/sound_$index';
    playable.add(path);
    return AlarmSound.custom(
      title: _names[index],
      path: path,
      sourceUri: 'content://preview/$index',
    );
  }

  @override
  Future<bool> canPlayDefault() async => _answer(defaultPlayable);

  @override
  Future<bool> canPlayFile(String path) async =>
      _answer(playable.contains(path));

  @override
  Future<void> deleteCopiesExcept(Set<String> keep) async => kept = {...keep};

  bool _answer(bool value) {
    if (broken) throw StateError('Không gọi được máy');
    return value;
  }
}
