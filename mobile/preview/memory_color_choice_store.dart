import 'package:flutter/services.dart';
import 'package:sayremind/core/color_choice/color_choice_store.dart';
import 'package:sayremind/theme/app_palette.dart';

class MemoryColorChoiceStore implements ColorChoiceStore {
  var value = AppColorChoice.blue;
  var failsWrite = false;

  @override
  Future<AppColorChoice> read() async => value;

  @override
  Future<void> write(AppColorChoice choice) async {
    if (failsWrite) throw PlatformException(code: 'write');
    value = choice;
  }
}
