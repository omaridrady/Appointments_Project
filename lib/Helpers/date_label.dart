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

/// "Tuesday 22 December", or "Tue 22 Dec" when short.
String dateLabel(DateTime date, {bool short = false}) {
  final month = _months[date.month - 1];
  return short
      ? "${shortWeekday(date)} ${date.day} ${month.substring(0, 3)}"
      : "${_weekdays[date.weekday % 7]} ${date.day} $month";
}
