// Màn giọng nói và các thẻ trên mọi cỡ máy, cỡ chữ, cả khi bàn phím mở.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/speech/speech_input.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../preview/fake_permissions.dart';
import '../../preview/fake_speech_input.dart';
import '../helpers/fake_ai_service.dart';
import '../helpers/fake_reminder_service.dart';
import '../helpers/pump_app.dart';
import '../helpers/screen_sizes.dart';

const longTitle =
    'Đóng tiền điện, tiền nước và tiền mạng của phòng trọ trước khi bị cắt';
final longSpoken = 'Chiều mai ba giờ nhắc tôi ${'đi nha sĩ ' * 12}';

/// Chiều cao bàn phím giả lập, theo chiều màn.
double keyboardHeight(Size size) => size.width > size.height ? 180 : 260;

void main() {
  late FakeReminderService service;
  late FakeSpeechInput speech;
  late FakeAiService ai;

  setUp(() {
    service = FakeReminderService([
      reminderAt('a', const Duration(days: 1), title: longTitle),
    ]);
    speech = FakeSpeechInput();
    ai = FakeAiService();
  });

  Future<void> open(
    WidgetTester tester, {
    FakePermissionGateway? gateway,
  }) async {
    final container = testContainer(
      service: service,
      speech: speech,
      ai: ai,
      permissions: gateway,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhấn để nói'));
    await tester.pumpAndSettle();
  }

  Future<void> say(WidgetTester tester) async {
    speech.say(longSpoken);
    await tester.pumpAndSettle();
  }

  void expectUsable(WidgetTester tester, Finder finder) {
    expectFullyVisible(tester, finder);
    expect(finder.hitTestable(), findsOneWidget);
  }

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );

  void showKeyboard(WidgetTester tester, Size size) {
    tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight(size));
  }

  /// Nút phải nằm trọn phía trên bàn phím.
  void expectAboveKeyboard(WidgetTester tester, Size size, Finder finder) {
    expectUsable(tester, finder);
    expect(
      tester.getRect(finder).bottom,
      lessThanOrEqualTo(size.height - keyboardHeight(size)),
    );
  }

  testOnPhones('đang nghe với câu dài: hai nút dùng được', (
    tester,
    size,
  ) async {
    await open(tester);
    speech.emit(SpeechWords(longSpoken));
    speech.emit(const SpeechLevel(1));
    await tester.pumpAndSettle();

    expectUsable(tester, button('Xong'));
    expectUsable(tester, button('Gõ tay'));
    expectUsable(tester, find.byTooltip('Đóng'));
  });

  testOnPhones('chưa cho micro: nút cho phép dùng được', (tester, size) async {
    final gateway = FakePermissionGateway(missing: {AppPermission.microphone});
    speech = FakeSpeechInput(
      micAllowed: () => gateway.isGranted(AppPermission.microphone),
    );
    await open(tester, gateway: gateway);

    expectUsable(tester, button('Cho phép micro'));
    await expectReachable(tester, find.textContaining('SayRemind cần micro'));
  });

  testOnPhones('thẻ tạo: nút Lưu dùng được, tới được mọi ô', (
    tester,
    size,
  ) async {
    ai.proposal = createProposal;
    await open(tester);
    await say(tester);

    expectUsable(tester, button('Lưu lịch'));
    expectUsable(tester, button('Hủy'));
    for (final label in [
      'Việc cần nhắc',
      'Hằng tháng',
      '+ Thêm ghi chú',
      'Chốt lịch này nhé?',
      'Chạm để đổi ngày giờ',
    ]) {
      await expectReachable(tester, find.text(label));
    }
  });

  testOnPhones('thẻ tạo, bàn phím mở: nhập được, nút Lưu trên bàn phím', (
    tester,
    size,
  ) async {
    ai.proposal = createProposal;
    await open(tester);
    await say(tester);

    for (final key in ['titleField', 'noteField']) {
      final field = find.byKey(Key(key));
      if (key == 'noteField') {
        final add = find.text('+ Thêm ghi chú');
        await tester.ensureVisible(add);
        await tester.pumpAndSettle();
        await tester.tap(add);
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      showKeyboard(tester, size);
      await tester.pumpAndSettle();
      await tester.enterText(field, longTitle);
      await tester.pumpAndSettle();

      expectAboveKeyboard(tester, size, button('Lưu lịch'));
      final input = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(input);
      await tester.pumpAndSettle();
      expect(input.hitTestable(), findsOneWidget);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
    }
  });

  testOnPhones('thẻ tạo lưu lỗi: tới được Thử lại, nút Lưu dùng được', (
    tester,
    size,
  ) async {
    ai.proposal = createProposal;
    await open(tester);
    await say(tester);
    service.failure = ApiException.network;
    await tester.tap(button('Lưu lịch'));
    await tester.pumpAndSettle();

    expectUsable(tester, button('Lưu lịch'));
    await expectReachable(tester, find.text('Thử lại'));
  });

  testOnPhones('thẻ tạo giờ đã qua: thấy được cảnh báo', (tester, size) async {
    ai.proposal = pastProposal;
    await open(tester);
    await say(tester);

    expectUsable(tester, button('Hủy'));
    await expectReachable(tester, find.textContaining('Giờ này đã qua'));
  });

  testOnPhones('thẻ sửa tên dài + đổi mọi mục: bảng không tràn', (
    tester,
    size,
  ) async {
    ai.proposal = updateProposal('a', {
      'title': 'Nộp học phí học kỳ hai trước hạn của nhà trường',
      'remind_at': '2026-11-28T09:00:00+07:00',
      'repeat': 'monthly',
      'note': 'Mang theo thẻ sinh viên và biên lai học kỳ trước',
    });
    await open(tester);
    await say(tester);
    // Đổi sang lặp nên giờ đã qua không bị chặn
    expectUsable(tester, button('Lưu thay đổi'));
    await expectReachable(tester, find.text('Đổi thành'));
    await expectReachable(tester, find.text('Đang là'));
    await expectReachable(tester, find.textContaining('Mang theo thẻ'));
  });

  testOnPhones('thẻ sửa giờ đã qua: tới được ô chọn giờ', (tester, size) async {
    ai.proposal = updateProposal('a', {
      'remind_at': '2026-11-28T09:00:00+07:00',
    });
    await open(tester);
    await say(tester);

    expectUsable(tester, button('Lưu thay đổi'));
    await expectReachable(tester, find.textContaining('Giờ này đã qua'));
  });

  testOnPhones('thẻ xóa: tới được hai nút, cả khi báo lỗi', (
    tester,
    size,
  ) async {
    ai.proposal = deleteProposal('a');
    await open(tester);
    await say(tester);

    await expectReachable(tester, button('Giữ lại'));
    await expectReachable(tester, button('Xóa'));
    service.failure = ApiException.network;
    await tester.tap(button('Xóa'));
    await tester.pumpAndSettle();
    await expectReachable(tester, button('Xóa'));
    expect(button('Xóa').hitTestable(), findsOneWidget);
  });

  testOnPhones('thẻ trả lời dài: nút dùng được, đọc được hết', (
    tester,
    size,
  ) async {
    ai.proposal = answerProposal;
    await open(tester);
    await say(tester);

    expectUsable(tester, button('Nói tiếp'));
    expectUsable(tester, button('Đóng'));
    await expectReachable(tester, find.text('Hôm nay bạn có 2 lịch.'));
  });

  testOnPhones('form tay sau khi AI lỗi, bàn phím mở', (tester, size) async {
    ai.failure = const ApiException(
      message: 'm',
      code: 'AI_UNAVAILABLE',
      statusCode: 502,
    );
    await open(tester);
    await say(tester);

    await expectReachable(tester, find.text('Trợ lý AI đang lỗi'));
    final field = find.byKey(const Key('titleField'));
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.tap(field);
    showKeyboard(tester, size);
    await tester.pumpAndSettle();

    expectAboveKeyboard(tester, size, button('Lưu lịch'));
  });
}
