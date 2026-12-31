const _weekdays = [
  "Sunday",
  "Monday",
  "Tuesday",
  "Wednesday",
  "Thursday",
  "Friday",
  "Saturday",
];

const _months = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

/// "Tue"
String shortWeekday(DateTime date) =>
    _weekdays[date.weekday % 7].substring(0, 3);

String shortMonth(DateTime date) => _months[date.month - 1].substring(0, 3);

/// Formats the selected booking date.
String dateLabel(DateTime date, {bool short = false}) {
  final month = _months[date.month - 1];
  return short
      ? "${shortWeekday(date)}, ${date.day} ${shortMonth(date)}"
      : "${_weekdays[date.weekday % 7]}, ${date.day} $month";
}
