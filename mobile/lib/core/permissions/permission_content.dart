import 'package:flutter/material.dart';

import 'app_permission.dart';
import '../../theme/app_icons.dart';

/// Chữ và biểu tượng của một quyền.
typedef PermissionContent = ({
  String name,
  String title,
  String reason,
  String howTo,
  String actionLabel,
  String consequence,
  IconData icon,
});

const _allow = 'Cho phép';
const _openSettings = 'Mở cài đặt';

PermissionContent permissionContent(
  AppPermission permission,
) => switch (permission) {
  AppPermission.microphone => (
    name: 'Micro',
    title: 'Cho phép dùng micro',
    reason:
        'Để nghe bạn nói và chuyển thành lịch nhắc. Micro chỉ bật khi '
        'bạn bấm nút nói.',
    howTo: 'Bấm "Cho phép", rồi chọn "Khi dùng ứng dụng".',
    actionLabel: _allow,
    consequence: 'Thiếu thì không nói để đặt lịch được; vẫn nhập tay được.',
    icon: AppIcons.mic,
  ),
  AppPermission.notifications => (
    name: 'Thông báo',
    title: 'Bật thông báo',
    reason: 'Để hiện báo thức, tóm tắt buổi sáng và nhắc lịch đã lỡ.',
    howTo: 'Bấm "Cho phép", rồi chọn "Cho phép" trong hộp hỏi.',
    actionLabel: _allow,
    consequence: 'Thiếu thì máy có thể không hiện thông báo báo thức, lỡ hẹn và tóm tắt sáng.',
    icon: AppIcons.notification,
  ),
  AppPermission.exactAlarm => (
    name: 'Báo thức đúng giờ',
    title: 'Kêu đúng từng phút',
    reason: 'Để chuông kêu đúng giờ hẹn, không bị máy dời lại.',
    howTo: 'Bấm "Mở cài đặt", bật "Cho phép đặt báo thức và lời nhắc".',
    actionLabel: _openSettings,
    consequence: 'Thiếu thì báo thức có thể kêu trễ hoặc không đặt được.',
    icon: AppIcons.alarm,
  ),
  AppPermission.fullScreen => (
    name: 'Hiện toàn màn hình',
    title: 'Bật màn hình khi đang khóa',
    reason: 'Để báo thức hiện lên cả khi điện thoại đang khóa.',
    howTo: 'Bấm "Mở cài đặt", bật quyền hiện thông báo toàn màn hình.',
    actionLabel: _openSettings,
    consequence:
        'Thiếu thì lúc khóa máy, báo thức có thể chỉ hiện như một thông báo.',
    icon: AppIcons.fullScreen,
  ),
  AppPermission.battery => (
    name: 'Bỏ tối ưu pin',
    title: 'Đừng để máy tắt app',
    reason:
        'Máy Xiaomi, Oppo, Samsung hay tự tắt app để tiết kiệm pin, '
        'làm mất báo thức.',
    howTo: 'Bấm "Cho phép", rồi đồng ý cho app chạy không giới hạn pin.',
    actionLabel: _allow,
    consequence:
        'Thiếu thì máy có thể tắt app để tiết kiệm pin và làm lỡ báo thức.',
    icon: AppIcons.battery,
  ),
};

/// Cách quyền hiện trên màn Kiểm tra báo thức. Đã bật và chưa bật khác nhau cả
/// biểu tượng lẫn chữ, không chỉ khác màu.
typedef PermissionStatusView = ({String label, IconData icon, bool canEnable});

PermissionStatusView permissionStatusView({required bool granted}) => granted
    ? (label: 'Đã bật', icon: AppIcons.check, canEnable: false)
    : (label: 'Chưa bật', icon: AppIcons.warning, canEnable: true);

/// Câu tổng kết đầu màn Kiểm tra báo thức.
String permissionSummary(Map<AppPermission, bool> granted) {
  final missing = granted.values.where((value) => !value).length;
  return missing == 0
      ? 'Máy đã sẵn sàng để báo thức kêu.'
      : 'Còn $missing mục chưa bật. Báo thức có thể không kêu đúng.';
}
