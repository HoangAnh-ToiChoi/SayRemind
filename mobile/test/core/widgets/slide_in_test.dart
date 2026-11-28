import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/widgets/slide_in.dart';
import 'package:sayremind/theme/app_theme.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.light(),
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: app ?? const SizedBox.shrink(),
  ),
  home: Scaffold(
    body: Align(alignment: Alignment.topLeft, child: child),
  ),
);

double _top(WidgetTester tester) => tester.getTopLeft(find.text('thẻ')).dy;

void main() {
  testWidgets('bắt đầu thấp hơn rồi trượt lên đúng chỗ', (tester) async {
    await tester.pumpWidget(_host(const SlideIn(child: Text('thẻ'))));
    final start = _top(tester);
    await tester.pumpAndSettle();

    expect(start, greaterThan(_top(tester)));
    expect(_top(tester), 0);
  });

  testWidgets('phần đứng sau xuất hiện trễ hơn', (tester) async {
    await tester.pumpWidget(_host(const SlideIn(order: 3, child: Text('thẻ'))));
    final start = _top(tester);
    await tester.pump(const Duration(milliseconds: 80));

    expect(_top(tester), start);
    await tester.pumpAndSettle();
    expect(_top(tester), 0);
  });

  testWidgets('giảm chuyển động thì đứng yên ngay từ đầu', (tester) async {
    await tester.pumpWidget(
      _host(const SlideIn(child: Text('thẻ')), reduceMotion: true),
    );
    await tester.pump();

    expect(_top(tester), 0);
  });
}
