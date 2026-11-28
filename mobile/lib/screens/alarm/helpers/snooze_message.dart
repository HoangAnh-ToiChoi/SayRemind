import '../../../core/format/date_labels.dart';

/// Câu báo sau khi Hoãn. [wall] là giờ treo tường sẽ kêu lại.
String snoozeMessage(DateTime wall) => 'Sẽ nhắc lại lúc ${timeLabel(wall)}';
