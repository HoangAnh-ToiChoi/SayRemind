import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';

/// Màn tạm cho tới khi có danh sách lịch.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SayRemind')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.screenPadding),
          child: Text('Danh sách lịch sẽ hiện ở đây.'),
        ),
      ),
    );
  }
}
