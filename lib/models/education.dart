import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// DRF's `DateField` only accepts "YYYY-MM-DD", not a full timestamp.
String _dateToJson(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String? _nullableDateToJson(DateTime? date) =>
    date == null ? null : _dateToJson(date);

DateTime _dateFromJson(String value) => DateTime.parse(value);

DateTime? _nullableDateFromJson(String? value) =>
    value == null || value.isEmpty ? null : DateTime.parse(value);

/// Education entry mirroring the Django `Education` model and its serializer.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  /// Matches `CharField(max_length=100)` on the Django model.
  static const int maxTextLength = 100;

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String facultyOrMajor;
  final String degree;
  @JsonKey(toJson: _dateToJson, fromJson: _dateFromJson)
  final DateTime startedAt;
  @JsonKey(toJson: _nullableDateToJson, fromJson: _nullableDateFromJson)
  final DateTime? endedAt;
  @JsonKey(defaultValue: '')
  final String description;

  // Read-only values computed by the server.
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  const Education({
    required this.institution,
    required this.facultyOrMajor,
    required this.degree,
    required this.startedAt,
    this.endedAt,
    this.description = '',
    this.id,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  Map<String, dynamic> toJson() => _$EducationToJson(this);

  /// Same rule as the server's read-only `is_ongoing` property.
  bool get isOngoing => endedAt == null;

  /// Period label like the Django site, e.g. "Aug 2025 – Present".
  String get period {
    final end = endedAt;
    return '${formatMonth(startedAt)} – ${end == null ? 'Present' : formatMonth(end)}';
  }

  /// Formats a date as "Aug 2025".
  static String formatMonth(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  /// Formats a date as "17 Aug 2025".
  static String formatDate(DateTime date) => '${date.day} ${formatMonth(date)}';

  /// Required text up to [maxTextLength] characters; spaces alone are rejected.
  static String? validateRequiredText(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required.';
    if (text.length > maxTextLength) {
      return '$label must be at most $maxTextLength characters.';
    }
    return null;
  }

  static String? validateStartDate(DateTime? value) =>
      value == null ? 'Start date is required.' : null;

  /// End date is optional (ongoing) but cannot come before [start].
  static String? validateEndDate(DateTime? end, DateTime? start) {
    if (end == null || start == null) return null;
    return end.isBefore(start) ? 'End date cannot be before start date.' : null;
  }
}
