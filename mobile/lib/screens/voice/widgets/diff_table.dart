import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/diff_rows.dart';

/// Bảng ba cột: mục / hiện tại / sau khi sửa. Mục đổi được in đậm trên nền
/// nhấn, không chỉ khác màu chữ.
class DiffTable extends StatelessWidget {
  const DiffTable({super.key, required this.rows});

  final List<DiffRow> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final heading = text.labelMedium?.copyWith(color: AppColors.inkMuted);
    final changed = text.titleSmall?.copyWith(color: AppColors.brandStrong);
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(),
        1: FlexColumnWidth(1.4),
        2: FlexColumnWidth(1.4),
      },
      border: const TableBorder(
        horizontalInside: BorderSide(color: AppColors.line),
      ),
      children: [
        TableRow(
          children: [
            _cell('', heading),
            _cell('Hiện tại', heading),
            _cell('Sau khi sửa', heading),
          ],
        ),
        for (final row in rows)
          TableRow(
            children: [
              _cell(row.label, heading),
              _cell(row.before, text.bodySmall),
              row.changed
                  ? ColoredBox(
                      color: AppColors.brandSoft,
                      child: _cell(row.after, changed),
                    )
                  : _cell(row.after, text.bodySmall),
            ],
          ),
      ],
    );
  }

  Widget _cell(String value, TextStyle? style) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.s4,
      vertical: AppSizes.s8,
    ),
    child: Text(value, style: style),
  );
}
