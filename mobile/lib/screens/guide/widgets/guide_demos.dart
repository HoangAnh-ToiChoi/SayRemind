// Hình minh họa của hướng dẫn: chỉ để nhìn, không bấm được.
import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';

/// Khung nền xanh nhạt. Trình đọc màn hình bỏ qua vì chữ bên dưới đã nói đủ.
class DemoFrame extends StatelessWidget {
  const DemoFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSizes.s16),
        decoration: BoxDecoration(
          color: AppColors.brandSoft,
          borderRadius: BorderRadius.circular(AppSizes.rHero),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.s8,
          children: children,
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.child, this.color});

  final Widget child;

  /// null là nền thẻ.
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSizes.s12),
    decoration: BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.rField),
    ),
    child: child,
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.filled = true});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) => _Box(
    color: filled ? AppColors.brand : AppColors.surface,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: AppText.label.copyWith(
        color: filled ? AppColors.surface : AppColors.ink,
      ),
    ),
  );
}

class ListDemo extends StatelessWidget {
  const ListDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DemoFrame(
      children: [
        _Box(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('VIỆC KẾ TIẾP', style: text.labelMedium),
              Text(
                '15:00',
                style: AppText.demoTime.copyWith(color: AppColors.brand),
              ),
              Text('Uống thuốc huyết áp', style: text.titleSmall),
            ],
          ),
        ),
        Row(
          spacing: AppSizes.s12,
          children: [
            Text('17:00', style: text.labelMedium),
            Expanded(
              child: _Box(
                child: Text('Họp nhóm đồ án', style: text.titleSmall),
              ),
            ),
          ],
        ),
        const Align(
          alignment: Alignment.centerRight,
          child: SizedBox.square(
            dimension: AppSizes.minTouch,
            child: _Box(child: FittedBox(child: Icon(AppIcons.add))),
          ),
        ),
        const _Pill('Nhấn để nói'),
      ],
    );
  }
}

class VoiceDemo extends StatelessWidget {
  const VoiceDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DemoFrame(
      children: [
        _Box(
          child: Text(
            '“Ngày mai 3 giờ chiều nhắc tui đi họp”',
            style: text.bodyMedium,
          ),
        ),
        _Box(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s4,
            children: [
              Text(
                '15:00',
                style: AppText.demoTime.copyWith(color: AppColors.brand),
              ),
              Text('Đi họp · Ngày mai', style: text.titleSmall),
              const _Pill('Lưu lịch'),
            ],
          ),
        ),
      ],
    );
  }
}

class AlarmDemo extends StatelessWidget {
  const AlarmDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      children: [
        Center(
          child: Container(
            width: AppSizes.guideClock,
            height: AppSizes.guideClock,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.brandRing,
                width: AppSizes.s8,
              ),
            ),
            child: const Text(
              '15:00',
              textScaler: TextScaler.noScaling,
              style: AppText.headline,
            ),
          ),
        ),
        const Row(
          spacing: AppSizes.s8,
          children: [
            Expanded(child: _Pill('Xong')),
            Expanded(child: _Pill('Hoãn 10 phút', filled: false)),
          ],
        ),
      ],
    );
  }
}
