import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Các cỡ máy Android cần kiểm (kích thước logic), gồm một cỡ nằm ngang.
const phoneSizes = [
  Size(320, 568),
  Size(360, 640),
  Size(412, 915),
  Size(740, 360),
];
const textScales = [1.0, 1.3];

/// Chạy [body] cho mọi cặp cỡ máy và cỡ chữ.
void testOnPhones(
  String description,
  Future<void> Function(WidgetTester tester, Size size) body,
) {
  for (final size in phoneSizes) {
    for (final scale in textScales) {
      final name =
          '$description (${size.width.toInt()}x${size.height.toInt()}, '
          'chữ $scale)';
      testWidgets(name, (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await body(tester, size);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

/// Thấy trọn vẹn ngay lúc này: nằm trong màn và trong mọi khung cuộn bọc nó.
void expectFullyVisible(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);
  final rect = tester.getRect(finder);
  final view = tester.view.physicalSize / tester.view.devicePixelRatio;
  final frames = [
    Offset.zero & view,
    for (final element
        in find
            .ancestor(of: finder, matching: find.byType(Scrollable))
            .evaluate())
      tester.getRect(find.byElementPredicate((e) => e == element)),
  ];
  for (final frame in frames) {
    expect(
      frame.inflate(0.5).contains(rect.topLeft) &&
          frame.inflate(0.5).contains(rect.bottomRight),
      isTrue,
      reason: '$finder ở $rect bị cắt bởi khung $frame',
    );
  }
}

/// Cuộn tới được rồi thì thấy trọn vẹn.
Future<void> expectReachable(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  expectFullyVisible(tester, finder);
}
