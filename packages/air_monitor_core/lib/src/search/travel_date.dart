/// Calendar date without time or time zone (an airport-local travel day).
final class TravelDate implements Comparable<TravelDate> {
  const TravelDate._(this.year, this.month, this.day);

  /// Creates a date, rejecting impossible values such as 2026-02-30.
  factory TravelDate(int year, int month, int day) {
    final probe = DateTime.utc(year, month, day);
    if (probe.year != year || probe.month != month || probe.day != day) {
      throw ArgumentError('Invalid calendar date: $year-$month-$day');
    }
    if (year < 2000 || year > 2100) {
      throw ArgumentError.value(year, 'year', 'Out of supported range');
    }
    return TravelDate._(year, month, day);
  }

  /// The calendar date of [dateTime] as seen in its own zone.
  factory TravelDate.fromDateTime(DateTime dateTime) =>
      TravelDate(dateTime.year, dateTime.month, dateTime.day);

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Parses `YYYY-MM-DD`.
  factory TravelDate.parse(String iso) {
    final match = _isoPattern.firstMatch(iso.trim());
    if (match == null) throw FormatException('Expected YYYY-MM-DD', iso);
    try {
      return TravelDate(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
    } on ArgumentError {
      throw FormatException('Invalid calendar date', iso);
    }
  }

  final int year;
  final int month;
  final int day;

  DateTime get _utcMidnight => DateTime.utc(year, month, day);

  TravelDate addDays(int days) =>
      TravelDate.fromDateTime(_utcMidnight.add(Duration(days: days)));

  /// Whole days from this date to [other] (negative if [other] is earlier).
  int daysUntil(TravelDate other) =>
      other._utcMidnight.difference(_utcMidnight).inDays;

  bool isBefore(TravelDate other) => compareTo(other) < 0;
  bool isAfter(TravelDate other) => compareTo(other) > 0;

  @override
  int compareTo(TravelDate other) => _utcMidnight.compareTo(other._utcMidnight);

  String toIso() => '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is TravelDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
