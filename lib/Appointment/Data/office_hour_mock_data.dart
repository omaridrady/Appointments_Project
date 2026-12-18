import 'package:appointments_projects_app/models/dto_office_hour.dart';

class OfficeHourMockData {
  static List<DtoOfficeHour> getOfficeHours(String professorId) {
    switch (professorId) {
      case "P001":
        return [
          DtoOfficeHour(
            id: 1,
            day: 2,
            startTime: "11:00:00",
            endTime: "12:00:00",
          ),
          DtoOfficeHour(
            id: 2,
            day: 4,
            startTime: "10:00:00",
            endTime: "11:00:00",
          ),
        ];

      case "P002":
        return [
          DtoOfficeHour(
            id: 3,
            day: 3,
            startTime: "10:00:00",
            endTime: "11:00:00",
          ),
        ];

      case "P003":
        return [
          DtoOfficeHour(
            id: 4,
            day: 4,
            startTime: "12:00:00",
            endTime: "13:00:00",
          ),
        ];

      case "P004":
        return [
          DtoOfficeHour(
            id: 5,
            day: 1,
            startTime: "10:00:00",
            endTime: "11:00:00",
          ),
        ];

      case "P005":
        return [
          DtoOfficeHour(
            id: 6,
            day: 4,
            startTime: "09:30:00",
            endTime: "10:30:00",
          ),
        ];

      default:
        return [];
    }
  }

  static DateTime nextDateForDay(
    int day, {
    int weeksAhead = 0,
    DateTime? from,
  }) {
    final now = from ?? DateTime.now();

    final currentDay = now.weekday % 7;

    int daysUntil = (day - currentDay + 7) % 7;

    if (daysUntil == 0) {
      daysUntil = 7;
    }

    return DateTime(
      now.year,
      now.month,
      now.day + daysUntil + (weeksAhead * 7),
    );
  }

  static List<DateTime> getBlockedDates(String professorId) {
    switch (professorId) {
      case "P002":
        return [nextDateForDay(3)];

      case "P004":
        return [nextDateForDay(1)];

      default:
        return [];
    }
  }
}
