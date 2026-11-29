import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/color_choice/color_choice_provider.dart';
import '../../../core/widgets/slide_in.dart';
import 'color_dialog.dart';
import 'settings_group.dart';

/// Dòng "Màu giao diện"; chạm vào mở hộp chọn.
class ColorRow extends ConsumerWidget {
  const ColorRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingsRow(
    label: 'Màu giao diện',
    value: ref.watch(colorChoiceProvider).label,
    onTap: () => showDialog<void>(
      context: context,
      builder: (_) => const SlideIn(child: ColorDialog()),
    ),
  );
}
