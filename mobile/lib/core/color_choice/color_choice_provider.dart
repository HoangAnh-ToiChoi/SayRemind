import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_palette.dart';
import 'color_choice_store.dart';

final colorChoiceStoreProvider = Provider<ColorChoiceStore>(
  (ref) => const SecureColorChoiceStore(),
);

/// Đọc trước khi dựng app để khung hình đầu đã đúng màu.
final initialColorChoiceProvider = Provider<AppColorChoice>(
  (ref) => AppColorChoice.blue,
);

final colorChoiceProvider =
    NotifierProvider<ColorChoiceNotifier, AppColorChoice>(
      ColorChoiceNotifier.new,
    );

class ColorChoiceNotifier extends Notifier<AppColorChoice> {
  @override
  AppColorChoice build() => ref.watch(initialColorChoiceProvider);

  /// false khi máy không ghi được; màu cũ giữ nguyên.
  Future<bool> choose(AppColorChoice choice) async {
    try {
      await ref.read(colorChoiceStoreProvider).write(choice);
    } on PlatformException catch (error) {
      debugPrint('Không lưu được màu giao diện: ${error.code}');
      return false;
    }
    state = choice;
    return true;
  }
}
