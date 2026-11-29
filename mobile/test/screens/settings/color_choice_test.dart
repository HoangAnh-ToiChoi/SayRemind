import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';
import 'package:sayremind/screens/settings/settings_screen.dart';
import 'package:sayremind/screens/settings/widgets/alarm_group.dart';
import 'package:sayremind/theme/app_palette.dart';

import '../../../preview/memory_color_choice_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late MemoryColorChoiceStore store;

  setUp(() => store = MemoryColorChoiceStore());

  Future<ProviderContainer> open(
    WidgetTester tester, {
    AppColorChoice initial = AppColorChoice.blue,
  }) async {
    final container = testContainer(
      service: FakeReminderService(),
      colorStore: store,
      color: initial,
    );
    await pumpApp(tester, container, small: true);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Color themeColor(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(SettingsScreen))).colorScheme.primary;

  // Đường kẻ trong nhóm Báo thức lấy màu thẳng từ bảng, nằm dưới một widget
  // const và không theo dõi theme: không ép vẽ lại thì nó giữ màu cũ
  Color? lineColor(WidgetTester tester) => tester
      .widget<Divider>(
        find
            .descendant(
              of: find.byType(AlarmGroup),
              matching: find.byType(Divider),
            )
            .first,
      )
      .color;

  testWidgets('máy mới là màu xanh', (tester) async {
    await open(tester);

    expect(find.text('Màu giao diện'), findsOneWidget);
    expect(find.text('Xanh'), findsOneWidget);
    expect(themeColor(tester), AppPalette.blue.brand);
  });

  testWidgets('chọn Đỏ: đổi ngay cả màn đang mở, vẫn ở Cài đặt, có lưu', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.text('Màu giao diện'));
    await tap(tester, find.text('Đỏ'));

    expect(store.value, AppColorChoice.red);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(themeColor(tester), AppPalette.red.brand);
    expect(lineColor(tester), AppPalette.red.rowLine);
  });

  testWidgets('màn nằm phía sau cũng đổi màu khi quay lại', (tester) async {
    final container = await open(tester);
    await tap(tester, find.text('Màu giao diện'));
    await tap(tester, find.text('Đỏ'));

    container.read(routerProvider).pop();
    await tester.pumpAndSettle();

    final scaffold = tester.element(find.byType(RemindersScreen));
    expect(
      Theme.of(scaffold).scaffoldBackgroundColor,
      AppPalette.red.background,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('mở app với màu đã chọn từ trước, đổi về Xanh được', (
    tester,
  ) async {
    store.value = AppColorChoice.red;
    await open(tester, initial: AppColorChoice.red);
    expect(themeColor(tester), AppPalette.red.brand);

    await tap(tester, find.text('Màu giao diện'));
    await tap(tester, find.text('Xanh'));

    expect(store.value, AppColorChoice.blue);
    expect(themeColor(tester), AppPalette.blue.brand);
    expect(lineColor(tester), AppPalette.blue.rowLine);
  });

  testWidgets('không lưu được thì báo và giữ màu cũ', (tester) async {
    store.failsWrite = true;
    await open(tester);

    await tap(tester, find.text('Màu giao diện'));
    await tap(tester, find.text('Đỏ'));

    expect(find.textContaining('Không lưu được màu'), findsOneWidget);
    expect(themeColor(tester), AppPalette.blue.brand);
  });
}
