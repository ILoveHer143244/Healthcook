/// Meal plans are per week. A week starts on Monday; day 0 = Monday ... 6 = Sunday (same as the backend).
library;

/// "YYYY-MM-DD" of the Monday of the week that contains [date].
String mondayOf(DateTime date) {
  // Day arithmetic in the constructor (not subtract(Duration)), so a daylight-saving change cannot move it a day.
  final monday = DateTime(date.year, date.month, date.day - (date.weekday - 1));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${monday.year}-${two(monday.month)}-${two(monday.day)}';
}
