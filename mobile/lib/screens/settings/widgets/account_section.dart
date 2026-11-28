import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/slide_in.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';
import '../providers/account_provider.dart';
import 'delete_account_dialog.dart';
import 'logout_dialog.dart';

/// Đăng xuất và xóa tài khoản, cả hai đều hỏi lại.
class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key});

  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  // Hai lần chạm liền nhau không được mở hai hộp
  var _asking = false;

  Future<void> _ask(Future<void> Function() open) async {
    if (_asking) return;
    _asking = true;
    try {
      await open();
    } finally {
      _asking = false;
    }
  }

  Future<void> _logout() => _ask(() async {
    final actions = ref.read(accountProvider);
    final unsent = await actions.unsentDoneCount();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => SlideIn(
        child: LogoutDialog(unsent: unsent, onLogout: actions.logout),
      ),
    );
  });

  Future<void> _deleteAccount() => _ask(() {
    final actions = ref.read(accountProvider);
    return showDialog<void>(
      context: context,
      builder: (_) =>
          SlideIn(child: DeleteAccountDialog(onDelete: actions.deleteAccount)),
    );
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        OutlinedButton.icon(
          onPressed: _logout,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.ink,
            minimumSize: const Size.fromHeight(AppSizes.buttonHeightBottom),
          ),
          icon: const Icon(AppIcons.logOut),
          label: const Text('Đăng xuất'),
        ),
        TextButton(
          onPressed: _deleteAccount,
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('Xóa tài khoản'),
        ),
      ],
    );
  }
}
