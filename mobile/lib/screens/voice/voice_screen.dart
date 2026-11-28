import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../theme/app_colors.dart';
import 'providers/voice_provider.dart';
import 'providers/voice_state.dart';
import 'widgets/listening_view.dart';
import 'widgets/problem_view.dart';
import 'widgets/proposal_view.dart';
import 'widgets/thinking_view.dart';

/// Đang nghe, rồi thẻ xác nhận đè lên cùng màn.
class VoiceScreen extends ConsumerWidget {
  const VoiceScreen({super.key});

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  void _finish(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    _close(context);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  // Màn khác đè lên (chạm thông báo) thì không được nghe tiếp. Đang đóng màn
  // thì route không còn active: để nguyên cho hết chuyển động
  void _pauseWhenCovered(BuildContext context, WidgetRef ref) {
    if (ModalRoute.isCurrentOf(context) ?? true) return;
    if (!(ModalRoute.of(context)?.isActive ?? false)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) ref.read(voiceProvider.notifier).pause();
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _pauseWhenCovered(context, ref);
    ref.listen(voiceProvider, (_, next) {
      // Form tay thế chỗ màn này: bấm quay lại là về danh sách
      if (next is VoiceFallback) {
        context.pushReplacement(Routes.reminderNew, extra: next.entry);
      }
    });
    final state = ref.watch(voiceProvider);
    return Scaffold(
      backgroundColor: state is VoiceProposal
          ? AppColors.backdrop
          : AppColors.background,
      body: SafeArea(bottom: false, child: _body(context, ref, state)),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, VoiceState state) {
    final voice = ref.read(voiceProvider.notifier);
    void close() => _close(context);
    return switch (state) {
      VoiceListening() => ListeningView(
        state: state,
        onClose: close,
        onType: voice.typeInstead,
        onFinish: voice.finish,
      ),
      VoiceThinking(:final heard) => ThinkingView(heard: heard, onClose: close),
      VoiceProblem(:final issue) => ProblemView(
        issue: issue,
        onClose: close,
        onType: voice.typeInstead,
        onAction: issue == VoiceIssue.permissionDenied
            ? voice.allowMicrophone
            : voice.listen,
      ),
      VoiceProposal(:final heard, :final card) => ProposalView(
        heard: heard,
        card: card,
        onClose: close,
        onFinished: (message) => _finish(context, message),
        onTalkAgain: voice.listen,
      ),
      VoiceFallback() => const SizedBox.shrink(),
    };
  }
}
