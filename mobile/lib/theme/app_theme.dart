import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_icons.dart';
import 'app_sizes.dart';
import 'app_text.dart';
import 'page_transitions.dart';

abstract final class AppTheme {
  static ColorScheme get _scheme => ColorScheme.light(
    primary: AppColors.brand,
    onPrimary: AppColors.surface,
    primaryContainer: AppColors.brandSoft,
    onPrimaryContainer: AppColors.brandStrong,
    secondary: AppColors.brandStrong,
    onSecondary: AppColors.surface,
    secondaryContainer: AppColors.brandSoft,
    onSecondaryContainer: AppColors.brandStrong,
    error: AppColors.danger,
    onError: AppColors.surface,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: AppColors.dangerInk,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkMuted,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
    scrim: AppColors.scrim,
  );

  static const _buttonShape = StadiumBorder();

  static const _buttonSize = Size(
    AppSizes.minTouch,
    AppSizes.buttonHeightSheet,
  );

  /// Bóng mờ của ô nổi (việc kế tiếp, hộp lớn).
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: AppColors.shadow,
      blurRadius: AppSizes.elevationBlur,
      offset: Offset(0, AppSizes.elevationOffset),
    ),
  ];

  static ThemeData light() {
    return ThemeData(
      colorScheme: _scheme,
      fontFamily: AppText.fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: _textTheme(),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: SlideUpPageTransitionsBuilder()},
      ),
      // Nút quay lại, đóng do Flutter tự thêm cũng dùng cùng bộ icon
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(AppIcons.back),
        closeButtonIconBuilder: (_) => const Icon(AppIcons.close),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: AppColors.headerLine)),
        titleTextStyle: AppText.screenTitle.copyWith(color: AppColors.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _buttonSize,
          shape: _buttonShape,
          textStyle: AppText.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _buttonSize,
          shape: _buttonShape,
          side: BorderSide(color: AppColors.lineStrong),
          textStyle: AppText.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size.square(AppSizes.minTouch),
          shape: _buttonShape,
          textStyle: AppText.button,
        ),
      ),
      inputDecorationTheme: _inputTheme(),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.rField),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBarrierColor: AppColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.rSheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        barrierColor: AppColors.scrim,
        titleTextStyle: AppText.title.copyWith(color: AppColors.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.rSheet),
        ),
      ),
      dividerTheme: DividerThemeData(color: AppColors.line),
    );
  }

  static InputDecorationThemeData _inputTheme() => InputDecorationThemeData(
    filled: true,
    fillColor: AppColors.surface,
    constraints: const BoxConstraints(minHeight: AppSizes.inputHeight),
    contentPadding: const EdgeInsets.all(AppSizes.s16),
    labelStyle: AppText.label.copyWith(color: AppColors.inkMuted),
    border: _inputBorder(AppColors.line),
    enabledBorder: _inputBorder(AppColors.line),
    focusedBorder: _inputBorder(AppColors.brand),
    errorBorder: _inputBorder(AppColors.danger),
    focusedErrorBorder: _inputBorder(AppColors.danger),
  );

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSizes.rField),
    borderSide: BorderSide(color: color),
  );

  static TextTheme _textTheme() => const TextTheme(
    displayLarge: AppText.alarmTime,
    headlineLarge: AppText.hero,
    headlineMedium: AppText.listening,
    headlineSmall: AppText.display,
    titleLarge: AppText.title,
    titleMedium: AppText.time,
    titleSmall: AppText.bodyStrong,
    bodyLarge: AppText.body,
    bodyMedium: AppText.body,
    bodySmall: AppText.caption,
    labelLarge: AppText.button,
    labelMedium: AppText.label,
    labelSmall: AppText.overline,
  ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
}
