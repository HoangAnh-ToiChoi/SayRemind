import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth_storage/auth_providers.dart';
import '../../core/widgets/slide_in.dart';
import '../../core/widgets/status_banner.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'helpers/login_error_message.dart';
import 'providers/login_provider.dart';
import 'widgets/consent_dialog.dart';
import 'widgets/google_login_button.dart';
import 'widgets/login_intro.dart';
import 'widgets/login_panel.dart';
import 'widgets/session_expired_banner.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const googleButtonKey = Key('googleLoginButton');

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Hai lần chạm liền nhau không được mở hai hộp
  var _asking = false;

  void _signIn() => ref.read(loginProvider.notifier).signIn();

  Future<void> _askThenSignIn() async {
    if (_asking) return;
    _asking = true;
    final agreed = await askLoginConsent(context);
    _asking = false;
    if (agreed && mounted) _signIn();
  }

  @override
  Widget build(BuildContext context) {
    final login = ref.watch(loginProvider);
    final expired = ref.watch(authStatusProvider) == AuthStatus.expired;
    final error = login.isLoading ? null : login.error;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.brand,
        // Màn đủ cao thì tấm trắng nằm đáy; màn thấp hoặc chữ to thì cuộn
        body: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Expanded(
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.s32),
                        child: Center(child: SlideIn(child: LoginIntro())),
                      ),
                    ),
                  ),
                  LoginPanel(
                    children: [
                      if (expired) const SessionExpiredBanner(),
                      if (error != null)
                        StatusBanner(
                          message: loginErrorMessage(error),
                          // Đã đồng ý ở lần bấm trước, không hỏi lại
                          onAction: _signIn,
                        ),
                      SlideIn(
                        order: 3,
                        child: GoogleLoginButton(
                          key: LoginScreen.googleButtonKey,
                          loading: login.isLoading,
                          onPressed: _askThenSignIn,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
