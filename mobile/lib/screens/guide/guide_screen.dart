import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../core/permissions/permissions_provider.dart';
import '../../core/widgets/slide_in.dart';
import 'constants/guide_copy.dart';
import 'widgets/guide_demos.dart';
import 'widgets/guide_page.dart';
import 'widgets/style_picker.dart';

/// Ba trang cách dùng: tự hiện sau khi hướng dẫn quyền, mở lại được từ Cài đặt.
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key});

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  var _index = 0;
  // Bấm đúp không được đóng luôn màn Cài đặt phía sau
  var _finished = false;

  void _finish() {
    if (_finished) return;
    _finished = true;
    unawaited(ref.read(guideStoreProvider).markUsageSeen());
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  void _next() {
    if (_index < guidePageCount - 1) {
      setState(() => _index++);
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final (content, illustration) = switch (_index) {
      0 => (listGuide, const <Widget>[ListDemo()]),
      1 => (voiceGuide, const <Widget>[VoiceDemo()]),
      _ => (alarmGuide, const <Widget>[AlarmDemo(), StylePickerCard()]),
    };
    return PopScope(
      // Nút quay lại của máy lùi từng trang trước khi rời hướng dẫn
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index--);
      },
      child: Scaffold(
        body: SafeArea(
          child: SlideIn(
            // Mỗi trang một khóa: sang trang thì trượt lên lại và về đầu trang
            key: ValueKey(_index),
            child: GuidePage(
              number: _index + 1,
              content: content,
              illustration: illustration,
              onNext: _next,
              onSkip: _index < guidePageCount - 1 ? _finish : null,
            ),
          ),
        ),
      ),
    );
  }
}
