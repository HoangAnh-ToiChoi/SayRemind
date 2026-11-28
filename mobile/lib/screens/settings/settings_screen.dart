import 'package:flutter/material.dart';

import '../../core/widgets/home_back_button.dart';
import '../../core/widgets/section_title.dart';
import '../../theme/app_sizes.dart';
import 'widgets/account_section.dart';
import 'widgets/alarm_check_tile.dart';
import 'widgets/alarm_prefs_section.dart';
import 'widgets/privacy_tile.dart';
import 'widgets/summary_settings_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Chỉ phần tóm tắt cần server: lỗi mạng vẫn đăng xuất, kiểm tra được
    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: const Text('Cài đặt'),
      ),
      body: const SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s8,
            children: [
              SectionTitle('Tóm tắt buổi sáng'),
              SummarySettingsSection(),
              SectionTitle('Báo thức'),
              AlarmCheckTile(),
              AlarmPrefsSection(),
              SectionTitle('Thông tin'),
              PrivacyTile(),
              SectionTitle('Tài khoản'),
              AccountSection(),
            ],
          ),
        ),
      ),
    );
  }
}
