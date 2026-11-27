import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';

/// Giữ chỗ cho các màn chưa làm để router đã đủ mọi đường dẫn.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.screenPadding),
          child: Text('Màn này đang được xây dựng.'),
        ),
      ),
    );
  }
}
