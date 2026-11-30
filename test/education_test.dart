import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/education.dart';

void main() {
  group('validateRequiredText', () {
    test('rejects empty and whitespace-only values', () {
      for (final value in [null, '', '   ', '\t\n']) {
        expect(
          Education.validateRequiredText(value, 'Institution'),
          'Institution is required.',
        );
      }
    });

    test('accepts exactly 100 characters and rejects 101', () {
      expect(Education.validateRequiredText('a' * 100, 'Degree'), isNull);
      expect(
        Education.validateRequiredText('a' * 101, 'Degree'),
        'Degree must be at most 100 characters.',
      );
    });

    test('ignores surrounding spaces when checking length', () {
      expect(Education.validateRequiredText('  ${'a' * 100}  ', 'X'), isNull);
    });
  });

  group('date rules', () {
    final start = DateTime(2025, 8, 18);

    test('start date is required', () {
      expect(Education.validateStartDate(null), 'Start date is required.');
      expect(Education.validateStartDate(start), isNull);
    });

    test('end date is optional and may equal the start date', () {
      expect(Education.validateEndDate(null, start), isNull);
      expect(Education.validateEndDate(start, start), isNull);
    });

    test('end date cannot be before the start date', () {
      expect(
        Education.validateEndDate(DateTime(2025, 8, 17), start),
        'End date cannot be before start date.',
      );
    });
  });

  group('period', () {
    test('shows Present while ongoing', () {
      final education = Education(
        institution: 'Universitas Indonesia',
        facultyOrMajor: 'Computer Science',
        degree: 'Bachelor',
        startedAt: DateTime(2025, 8, 18),
      );
      expect(education.isOngoing, isTrue);
      expect(education.period, 'Aug 2025 – Present');
    });

    test('shows the end month when finished', () {
      final education = Education(
        institution: 'SMA',
        facultyOrMajor: 'Science',
        degree: 'High School',
        startedAt: DateTime(2022, 7, 1),
        endedAt: DateTime(2025, 5, 31),
      );
      expect(education.isOngoing, isFalse);
      expect(education.period, 'Jul 2022 – May 2025');
      expect(Education.formatDate(DateTime(2025, 5, 31)), '31 May 2025');
    });
  });

  group('json', () {
    final json = <String, dynamic>{
      'id': '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
      'institution': 'Universitas Indonesia',
      'faculty_or_major': 'Computer Science',
      'degree': 'Bachelor',
      'started_at': '2025-08-18',
      'ended_at': null,
      'description': 'Fasilkom',
      'is_ongoing': true,
      'star_count': 2,
      'is_starred': false,
      'starred_by_names': 'a, b',
    };

    test('fromJson reads snake_case keys and dates', () {
      final education = Education.fromJson(json);

      expect(education.id, json['id']);
      expect(education.facultyOrMajor, 'Computer Science');
      expect(education.startedAt, DateTime(2025, 8, 18));
      expect(education.endedAt, isNull);
      expect(education.isOngoing, isTrue);
      expect(education.starCount, 2);
    });

    test('toJson sends date-only strings and omits read-only fields', () {
      final out = Education(
        institution: 'SMA',
        facultyOrMajor: 'Science',
        degree: 'High School',
        startedAt: DateTime(2022, 7, 1),
        endedAt: DateTime(2025, 5, 31),
        id: 'server-id',
      ).toJson();

      expect(out['faculty_or_major'], 'Science');
      expect(out['started_at'], '2022-07-01');
      expect(out['ended_at'], '2025-05-31');
      for (final key in [
        'id',
        'is_ongoing',
        'star_count',
        'is_starred',
        'starred_by_names',
      ]) {
        expect(out.containsKey(key), isFalse, reason: key);
      }
    });

    test('toJson sends null for an ongoing entry', () {
      final out = Education.fromJson(json).toJson();

      expect(out.containsKey('ended_at'), isTrue);
      expect(out['ended_at'], isNull);
    });

    test('missing description becomes an empty string', () {
      final missing = Map<String, dynamic>.of(json)..remove('description');
      final nulled = Map<String, dynamic>.of(json)..['description'] = null;

      expect(Education.fromJson(missing).description, '');
      expect(Education.fromJson(nulled).description, '');
    });
  });
}
