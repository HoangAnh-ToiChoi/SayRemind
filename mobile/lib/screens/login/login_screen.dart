import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth_storage/auth_providers.dart';
import '../../core/widgets/status_banner.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'helpers/login_error_message.dart';
import 'providers/login_provider.dart';
import 'widgets/google_login_button.dart';
import 'widgets/login_intro.dart';
import 'widgets/session_expired_banner.dart';
import '../../core/widgets/slide_in.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  static const googleButtonKey = Key('googleLoginButton');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final login = ref.watch(loginProvider);
    final expired = ref.watch(authStatusProvider) == AuthStatus.expired;
    final error = login.isLoading ? null : login.error;
    void signIn() => ref.read(loginProvider.notifier).signIn();

    return Scaffold(
      body: SafeArea(
        // Màn đủ cao thì nút nằm đáy; màn thấp hoặc chữ to thì cuộn
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.s24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSizes.s16,
                  children: [
                    const Expanded(
                      child: Center(child: SlideIn(child: LoginIntro())),
                    ),
                    if (expired) const SessionExpiredBanner(),
                    if (error != null)
                      StatusBanner(
                        message: loginErrorMessage(error),
                        onAction: signIn,
                      ),
                    SlideIn(
                      order: 3,
                      child: GoogleLoginButton(
                        key: googleButtonKey,
                        loading: login.isLoading,
                        onPressed: signIn,
                      ),
                    ),
                    Text(
                      'Khi tiếp tục, bạn đồng ý với Chính sách quyền riêng tư.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
