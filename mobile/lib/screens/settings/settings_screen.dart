import 'package:flutter/material.dart';

import '../../core/widgets/home_back_button.dart';
import '../../core/widgets/slide_in.dart';
import '../../theme/app_sizes.dart';
import 'widgets/account_section.dart';
import 'widgets/alarm_group.dart';
import 'widgets/color_row.dart';
import 'widgets/other_section.dart';
import 'widgets/permissions_section.dart';
import 'widgets/profile_card.dart';
import 'widgets/section_title.dart';
import 'widgets/settings_group.dart';

const _parts = <Widget>[
  ProfileCard(),
  PermissionsSection(),
  SectionTitle('Giao diện'),
  SettingsGroup(children: [ColorRow()]),
  SectionTitle('Báo thức'),
  AlarmGroup(),
  SectionTitle('Khác'),
  OtherSection(),
  AccountSection(),
];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Đầu trang đứng yên, phần dưới cuộn
    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: const Text('Cài đặt'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s12,
            children: [
              for (final (index, part) in _parts.indexed)
                SlideIn(order: index, child: part),
            ],
          ),
        ),
      ),
    );
  }
}
