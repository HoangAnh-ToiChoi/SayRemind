import 'package:flutter/material.dart';

import '../providers/voice_state.dart';
import '../../../theme/app_icons.dart';

typedef ProblemContent = ({
  String title,
  String message,
  String actionLabel,
  IconData icon,
});

const _retry = 'Thử lại';

ProblemContent problemContent(VoiceIssue issue) => switch (issue) {
  VoiceIssue.permissionDenied => (
    title: 'Chưa dùng được micro',
    message:
        'SayRemind cần micro để nghe bạn nói. Nếu máy không hỏi lại, hãy bật '
        'micro cho SayRemind trong Cài đặt.',
    actionLabel: 'Cho phép micro',
    icon: AppIcons.micOff,
  ),
  VoiceIssue.nothingHeard => (
    title: 'Chưa nghe thấy gì',
    message: 'Bấm "Nói lại" rồi nói rõ việc và giờ cần nhắc.',
    actionLabel: 'Nói lại',
    icon: AppIcons.notHeard,
  ),
  VoiceIssue.offline => (
    title: 'Không có mạng',
    message: 'Nhận giọng nói đang cần mạng. Kiểm tra mạng hoặc gõ tay.',
    actionLabel: _retry,
    icon: AppIcons.offline,
  ),
  VoiceIssue.failed => (
    title: 'Chưa nghe được',
    message: 'Micro đang bận hoặc bị lỗi. Thử lại sau giây lát.',
    actionLabel: _retry,
    icon: AppIcons.error,
  ),
  VoiceIssue.sessionExpired => (
    title: 'Phiên đăng nhập đã hết hạn',
    message: 'Đăng nhập lại để tiếp tục.',
    actionLabel: _retry,
    icon: AppIcons.exactTime,
  ),
};
