/// Một dòng của thẻ: lần nhắc đầu tiên và có được lưu hay không.
typedef Slot = ({DateTime at, bool selected});

class MultiCreateState {
  const MultiCreateState({
    required this.title,
    required this.note,
    required this.slots,
    this.busy = false,
    this.titleError,
    this.submitError,
  });

  final String title;
  final String note;
  final List<Slot> slots;
  final bool busy;
  final String? titleError;

  /// Lỗi khi gửi (mất mạng, server).
  final String? submitError;

  int get selectedCount => slots.where((slot) => slot.selected).length;

  /// Sửa gì thì lỗi cũ cũng hết hiệu lực: không truyền lỗi là xóa lỗi.
  MultiCreateState copyWith({
    String? title,
    String? note,
    List<Slot>? slots,
    bool? busy,
    String? titleError,
    String? submitError,
  }) => MultiCreateState(
    title: title ?? this.title,
    note: note ?? this.note,
    slots: slots ?? this.slots,
    busy: busy ?? this.busy,
    titleError: titleError,
    submitError: submitError,
  );
}
