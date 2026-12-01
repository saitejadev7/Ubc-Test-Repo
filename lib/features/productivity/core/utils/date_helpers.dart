class DateHelpers {
  DateHelpers._();

  /// Parses "yyyy-MM-dd HH:mm:ss" or ISO timestamps safely across all platforms.
  static DateTime? parseApiDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    try {
      final trimmed = value.trim();
      if (trimmed.contains('T')) {
        return DateTime.parse(trimmed);
      }
      final parts = trimmed.split(' ');
      final dateParts = parts[0].split('-').map(int.parse).toList();
      final timeParts = parts.length > 1
          ? parts[1].split(':').map((p) => int.parse(p.split('.')[0])).toList()
          : [0, 0, 0];

      return DateTime(
        dateParts[0],
        dateParts[1],
        dateParts[2],
        timeParts[0],
        timeParts.length > 1 ? timeParts[1] : 0,
        timeParts.length > 2 ? timeParts[2] : 0,
      );
    } catch (_) {
      return null;
    }
  }

  /// Formats DateTime back to backend string "yyyy-MM-dd HH:mm:ss".
  static String formatApiDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm:$ss';
  }

  /// Combines separate date "yyyy-MM-dd" and time "HH:mm" values.
  static String? combineDateTime(String? dateStr, String? timeStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return null;
    final time = (timeStr != null && timeStr.trim().isNotEmpty) ? timeStr.trim() : '09:00';
    return '$dateStr $time:00';
  }

  /// Checks if two DateTimes represent the exact same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Formats time in 24h format (HH:mm).
  static String formatTime(DateTime? date) {
    if (date == null) return '--:--';
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Formats date for HTML-like input value "yyyy-MM-dd".
  static String toDateInputValue(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}