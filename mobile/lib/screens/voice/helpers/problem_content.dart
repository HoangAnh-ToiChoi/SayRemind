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
        'Cho phép micro để SayRemind nghe được bạn nhé. Nếu máy không hỏi lại, '
        'bạn bật trong phần Cài đặt.',
    actionLabel: 'Cho phép micro',
    icon: AppIcons.micOff,
  ),
  VoiceIssue.nothingHeard => (
    title: 'Chưa nghe thấy gì',
    message: 'Bạn thử nói lại thêm lần nữa nhé.',
    actionLabel: 'Nói lại',
    icon: AppIcons.notHeard,
  ),
  VoiceIssue.offline => (
    title: 'Không có mạng',
    message: 'Cần có mạng để nghe bạn nói. Bạn xem lại mạng, hoặc gõ tay nhé.',
    actionLabel: _retry,
    icon: AppIcons.offline,
  ),
  VoiceIssue.failed => (
    title: 'Chưa nghe được',
    message: 'Micro đang bận một chút. Bạn thử lại sau giây lát nhé.',
    actionLabel: _retry,
    icon: AppIcons.error,
  ),
  VoiceIssue.sessionExpired => (
    title: 'Phiên đăng nhập đã hết hạn',
    message: 'Bạn đăng nhập lại để dùng tiếp nhé.',
    actionLabel: _retry,
    icon: AppIcons.exactTime,
  ),
};
