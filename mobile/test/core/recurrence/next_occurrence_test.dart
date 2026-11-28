import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';

const vn = 'Asia/Ho_Chi_Minh';

String? iso(DateTime? at) => at?.toIso8601String().replaceFirst('.000Z', 'Z');

DateTime utc(String text) => DateTime.parse(text).toUtc();

void main() {
  // Cùng file với contract test của backend: hai bên phải ra một kết quả
  final cases = (jsonDecode(
    File('../shared/recurrenceCases.json').readAsStringSync(),
  ) as List).cast<Map<String, dynamic>>();

  group('bộ ca dùng chung', () {
    test('có ít nhất 15 ca', () {
      expect(cases.length, greaterThanOrEqualTo(15));
    });

    for (final c in cases) {
      test(c['name'] as String, () {
        final got = nextOccurrence(
          remindAt: utc(c['remindAt'] as String),
          repeat: Repeat.values.byName(c['repeat'] as String),
          after: utc(c['after'] as String),
          timezone: c['timezone'] as String,
        );

        expect(iso(got), c['expected']);
      });
    }
  });

  group('đầu vào khác kiểu', () {
    test('nhận DateTime giờ máy, trả về UTC', () {
      final got = nextOccurrence(
        remindAt: utc('2027-03-01T01:00:00Z').toLocal(),
        repeat: Repeat.daily,
        after: utc('2027-03-02T00:00:00Z').toLocal(),
        timezone: vn,
      );

      expect(iso(got), '2027-03-02T01:00:00Z');
      expect(got?.isUtc, isTrue);
    });

    test('múi giờ lạ thì ném lỗi', () {
      expect(
        () => nextOccurrence(
          remindAt: utc('2027-03-01T01:00:00Z'),
          repeat: Repeat.daily,
          after: utc('2027-03-02T00:00:00Z'),
          timezone: 'Sai/MuiGio',
        ),
        throwsA(anything),
      );
    });
  });

  group('occurrencesBetween', () {
    List<String?> between(
      String from,
      String to, {
      Repeat repeat = Repeat.daily,
      String remindAt = '2027-02-01T01:00:00Z',
      int? limit,
    }) => occurrencesBetween(
      remindAt: utc(remindAt),
      repeat: repeat,
      from: utc(from),
      to: utc(to),
      timezone: vn,
      limit: limit ?? maxOccurrences,
    ).map(iso).toList();

    test('daily trong 1 tuần = 7 phần tử', () {
      final got = between('2027-03-01T00:00:00Z', '2027-03-08T00:00:00Z');

      expect(got, hasLength(7));
      expect(got.first, '2027-03-01T01:00:00Z');
      expect(got.last, '2027-03-07T01:00:00Z');
    });

    test('khoảng [from, to): from tính, to không tính', () {
      expect(between('2027-03-01T01:00:00Z', '2027-03-03T01:00:00Z'), [
        '2027-03-01T01:00:00Z',
        '2027-03-02T01:00:00Z',
      ]);
    });

    test('weekly trong 3 tuần', () {
      expect(
        between(
          '2027-03-01T00:00:00Z',
          '2027-03-22T00:00:00Z',
          repeat: Repeat.weekly,
        ),
        [
          '2027-03-01T01:00:00Z',
          '2027-03-08T01:00:00Z',
          '2027-03-15T01:00:00Z',
        ],
      );
    });

    test('monthly neo ngày cuối tháng', () {
      expect(
        between(
          '2027-02-01T00:00:00Z',
          '2027-05-01T00:00:00Z',
          repeat: Repeat.monthly,
          remindAt: '2027-01-31T01:00:00Z',
        ),
        [
          '2027-02-28T01:00:00Z',
          '2027-03-31T01:00:00Z',
          '2027-04-30T01:00:00Z',
        ],
      );
    });

    test('none chỉ trả khi nằm trong khoảng', () {
      expect(
        between(
          '2027-01-31T00:00:00Z',
          '2027-02-02T00:00:00Z',
          repeat: Repeat.none,
        ),
        ['2027-02-01T01:00:00Z'],
      );
      expect(
        between(
          '2027-02-02T00:00:00Z',
          '2027-02-09T00:00:00Z',
          repeat: Repeat.none,
        ),
        isEmpty,
      );
    });

    test('chặn ở số phần tử tối đa và theo limit', () {
      expect(
        between('2027-02-01T00:00:00Z', '2028-02-01T00:00:00Z'),
        hasLength(maxOccurrences),
      );
      expect(
        between('2027-02-01T00:00:00Z', '2027-03-01T00:00:00Z', limit: 1),
        ['2027-02-01T01:00:00Z'],
      );
    });

    test('to <= from thì rỗng', () {
      expect(between('2027-03-01T00:00:00Z', '2027-03-01T00:00:00Z'), isEmpty);
    });
  });
}
