const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Formats a date as `30 Nov 2026` in the device's local time zone.
String formatDate(DateTime date) {
  final local = date.toLocal();
  return '${local.day} ${_monthNames[local.month - 1]} ${local.year}';
}

/// Formats an experience period, e.g. `1 Agu 2026 - Sekarang`.
String formatPeriod(DateTime? start, DateTime? end) {
  final startText = start == null ? '?' : formatDate(start);
  final endText = end == null ? 'Sekarang' : formatDate(end);
  return '$startText - $endText';
}
