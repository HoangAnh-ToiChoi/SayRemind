import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';

/// Giữ chỗ cho các màn chưa làm để router đã đủ mọi đường dẫn.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;

  /// Lối vào màn con đã làm xong, khi màn này còn là chỗ giữ.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSizes.s16,
            children: [
              const Text('Màn này đang được xây dựng.'),
              if (label != null)
                OutlinedButton(onPressed: onAction, child: Text(label)),
            ],
          ),
        ),
      ),
    );
  }
}
