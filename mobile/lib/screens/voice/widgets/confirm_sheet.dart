import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_providers.dart';
import '../../../core/reminders/form/form_seed.dart';
import '../../../core/reminders/form/reminder_form_provider.dart';
import '../../../core/reminders/form/validate_reminder.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../core/widgets/revealed_banner.dart';
import '../helpers/diff_rows.dart';
import 'create_fields.dart';
import 'update_summary.dart';
import 'voice_buttons.dart';
import 'voice_sheet.dart';

/// Thẻ tạo ([seed] không có lịch gốc) hoặc thẻ sửa. Chỉ nút chính mới lưu.
class ConfirmSheet extends ConsumerStatefulWidget {
  const ConfirmSheet({
    super.key,
    required this.heard,
    required this.seed,
    required this.onCancel,
    required this.onSaved,
  });

  final String heard;
  final FormSeed seed;
  final VoidCallback onCancel;
  final VoidCallback onSaved;

  @override
  ConsumerState<ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends ConsumerState<ConfirmSheet> {
  // Giữ một đối tượng suốt đời thẻ để dữ liệu đang sửa không bị đặt lại
  late final FormSeed _seed = widget.seed;

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final notifier = ref.read(reminderFormProvider(_seed).notifier);
    if (await notifier.save() && mounted) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final provider = reminderFormProvider(_seed);
    final form = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final now = ref.watch(nowProvider);
    final clock = ref.watch(wallClockProvider);
    final today = clock.wallTimeOf(now);
    final busy = form.busy != null;
    // Báo ngay khi giờ đã qua, không đợi bấm lưu
    final pastError = notifier.check(now).time;
    final timeError = form.timeError ?? pastError;
    final original = _seed.original;
    final error = form.submitError;
    final saveLabel = original == null ? 'Lưu lịch' : 'Lưu thay đổi';

    return PopScope(
      canPop: !busy,
      child: VoiceSheet(
        heard: widget.heard,
        buttons: VoiceButtons(
          secondaryLabel: 'Hủy',
          onSecondary: busy ? null : widget.onCancel,
          primaryLabel: busy ? 'Đang lưu…' : saveLabel,
          onPrimary: busy || pastError != null ? null : _save,
          busy: busy,
        ),
        children: [
          Text(
            original == null ? 'Chốt lịch này nhé?' : 'Sửa lịch này nhé?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (error != null) RevealedBanner(message: error, onRetry: _save),
          AbsorbPointer(
            absorbing: busy,
            child: original == null
                ? CreateFields(
                    form: form,
                    notifier: notifier,
                    today: today,
                    timeError: timeError,
                  )
                : UpdateSummary(
                    rows: diffRows(original, notifier.draft, clock, today),
                  ),
          ),
          // Đề xuất sửa có giờ đã qua: cho chọn lại giờ ngay trên thẻ
          if (original != null && (_needsNewTime(now) || timeError != null))
            DateTimeFields(
              wall: form.wall,
              today: today,
              error: timeError,
              onDate: notifier.setDate,
              onTime: notifier.setTime,
            ),
        ],
      ),
    );
  }

  // Xét theo đề xuất gốc: chọn giờ mới xong thì hai ô không biến mất
  bool _needsNewTime(DateTime now) {
    final proposed = _seed.initial;
    if (proposed == null) return false;
    final errors = validateReminder(
      proposed,
      now: now,
      original: _seed.original,
    );
    return errors.time != null;
  }
}
