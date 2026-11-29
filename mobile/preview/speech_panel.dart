// Ô gõ "câu nói" của bản xem thử, nổi trên app khi máy nghe giả đang chờ.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sayremind/core/speech/speech_input.dart';
import 'package:sayremind/theme/app_colors.dart';
import 'package:sayremind/theme/app_sizes.dart';
import 'package:sayremind/theme/app_theme.dart';

import 'fake_speech_input.dart';

const _samples = {
  'Tạo': 'Chiều mai 3 giờ nhắc tôi đi nha sĩ',
  'Giờ đã qua': 'Hôm qua nhắc tôi gửi hồ sơ',
  'Sửa': 'Dời họp nhóm sang ngày mai',
  'Xóa': 'Xóa lịch gọi điện cho mẹ',
  'Hỏi': 'Hôm nay tôi có lịch gì?',
  'Lịch tuần': 'Đi học thứ Tư 7 giờ sáng, thứ Bảy 11 giờ trưa',
};
// Đủ lâu để thấy chữ hiện trên màn Đang nghe trước khi gửi
const _speaking = Duration(milliseconds: 800);
const _panelHeight = 172.0;
const _panelTop = 56.0;

class PreviewSpeechFrame extends StatelessWidget {
  const PreviewSpeechFrame({
    super.key,
    required this.speech,
    required this.child,
  });

  final FakeSpeechInput speech;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          child,
          ValueListenableBuilder(
            valueListenable: speech.listening,
            builder: (context, listening, _) => listening
                ? Positioned(
                    top: _panelTop,
                    left: AppSizes.s8,
                    right: AppSizes.s8,
                    height: _panelHeight,
                    child: _Host(child: _Panel(speech: speech)),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Ô nằm ngoài MaterialApp nên tự mang theo những thứ TextField cần. Không
/// dùng MaterialApp thứ hai vì nó tranh thanh địa chỉ của trình duyệt.
class _Host extends StatelessWidget {
  const _Host({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light(),
      child: Localizations(
        locale: const Locale('en', 'US'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
        ],
        child: DefaultTextEditingShortcuts(
          child: Overlay(
            initialEntries: [OverlayEntry(builder: (context) => child)],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatefulWidget {
  const _Panel({required this.speech});

  final FakeSpeechInput speech;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _say(String sentence) {
    final text = sentence.trim();
    if (text.isEmpty) return;
    final speech = widget.speech;
    speech.emit(SpeechWords(text));
    speech.emit(const SpeechLevel(0.8));
    final turn = speech.starts;
    Timer(_speaking, () {
      if (speech.starts == turn && speech.listening.value) speech.say(text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warningSoft,
      borderRadius: BorderRadius.circular(AppSizes.rCard),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.s8),
        child: Column(
          spacing: AppSizes.s4,
          children: [
            Row(
              spacing: AppSizes.s8,
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    onSubmitted: _say,
                    decoration: const InputDecoration(
                      hintText: 'Xem thử: gõ câu bạn "nói"',
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: () => _say(_text.text),
                  child: const Text('Nói'),
                ),
              ],
            ),
            Wrap(
              spacing: AppSizes.s4,
              children: [
                for (final sample in _samples.entries)
                  TextButton(
                    onPressed: () => _say(sample.value),
                    child: Text(sample.key),
                  ),
                TextButton(
                  onPressed: () => widget.speech.emit(const SpeechDone()),
                  child: const Text('Im lặng'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
