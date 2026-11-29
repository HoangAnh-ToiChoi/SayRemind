import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/theme/app_colors.dart';
import 'package:sayremind/theme/app_palette.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  tearDown(() => AppColors.use(AppPalette.blue));

  test('mặc định là bảng xanh, các màu cũ giữ nguyên', () {
    expect(AppColors.brand, const Color(0xFF1D4ED8));
    expect(AppColors.background, const Color(0xFFF5F7FA));
    expect(AppColors.ink, const Color(0xFF0F172A));
    expect(AppColors.danger, const Color(0xFFB42318));
    expect(AppColorChoice.blue.palette, same(AppPalette.blue));
  });

  test('đổi bảng thì token đổi theo, đổi lại được', () {
    AppColors.use(AppColorChoice.red.palette);

    expect(AppColors.brand, const Color(0xFFCC2C2C));
    expect(AppColors.alarmBg, const Color(0xFFFDF2F2));

    AppColors.use(AppPalette.blue);
    expect(AppColors.brand, const Color(0xFF1D4ED8));
  });

  for (final choice in AppColorChoice.values) {
    test('${choice.label}: chữ trên nút và nền đủ tương phản', () {
      final p = choice.palette;
      final pairs = {
        'chữ trắng trên nút chính': (p.surface, p.brand),
        'chữ trắng trên nút xóa': (p.surface, p.danger),
        'chữ đậm trên nền nhạt': (p.brandStrong, p.brandSoft),
        'màu chính trên nền nhạt': (p.brand, p.brandSoft),
        'chữ chính trên nền': (p.ink, p.background),
        'chữ phụ trên nền': (p.inkMuted, p.background),
        'chữ trên màn báo thức': (p.alarmInkMuted, p.alarmBg),
        'chữ báo lỗi': (p.dangerInk, p.dangerSoft),
      };
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(_contrast(value.$1, value.$2), greaterThan(4.5), reason: key);
      }
    });
  }

  test('bảng đỏ: nút xóa phải khác hẳn nút chính để khỏi bấm nhầm', () {
    final red = AppPalette.red;

    expect(_contrast(red.danger, red.brand), greaterThan(2.5));
  });
}
