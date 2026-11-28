const _mark = '**';

/// Tách chữ thành các đoạn (chữ, có in đậm): đoạn giữa hai dấu ** thì đậm.
List<(String, bool)> boldSegments(String markup) => [
  for (final (index, part) in markup.split(_mark).indexed)
    if (part.isNotEmpty) (part, index.isOdd),
];
