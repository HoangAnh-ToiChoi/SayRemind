import 'package:flutter/material.dart';

import '../../../core/reminders/form/validate_reminder.dart';

/// Ghi chú thu gọn sau nút "+ Thêm ghi chú"; đã có ghi chú thì mở sẵn.
class NoteField extends StatefulWidget {
  const NoteField({
    super.key,
    required this.note,
    required this.readOnly,
    required this.decoration,
    required this.onChanged,
  });

  final String note;
  final bool readOnly;
  final InputDecoration decoration;
  final ValueChanged<String> onChanged;

  @override
  State<NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<NoteField> {
  late final bool _hadNote = widget.note.trim().isNotEmpty;
  // Đã mở thì giữ mở, kể cả khi người dùng xóa hết chữ
  late bool _open = _hadNote;

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return Center(
        child: TextButton(
          onPressed: () => setState(() => _open = true),
          child: const Text('+ Thêm ghi chú'),
        ),
      );
    }
    return TextFormField(
      key: const Key('noteField'),
      initialValue: widget.note,
      readOnly: widget.readOnly,
      // Vừa bấm thêm thì mở bàn phím luôn
      autofocus: !_hadNote,
      maxLength: noteMaxLength,
      minLines: 1,
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
      onChanged: widget.onChanged,
      decoration: widget.decoration,
    );
  }
}
