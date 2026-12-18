import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';

class OfficeHourSlotGenerator {
  static List<DtoAppointmentSlot> generate({
    required DateTime date,
    required DtoOfficeHour officeHour,
    required int slotDuration,
    bool isBlocked = false,
    List<DateTime> takenStartTimes = const [],
  }) {
    const minDuration = Duration(minutes: 5);

    if (slotDuration < minDuration.inMinutes) {
      throw ArgumentError("Slot duration must be at least 5 minutes");
    }

    final slots = <DtoAppointmentSlot>[];

    final duration = Duration(minutes: slotDuration);

    var current = parseTime(date, officeHour.startTime);

    final end = parseTime(date, officeHour.endTime);

    while (end.difference(current) >= minDuration) {
      final remaining = end.difference(current);

      final actualDuration = remaining < duration ? remaining : duration;

      final slotEnd = current.add(actualDuration);

      final isTaken = takenStartTimes.any(
        (time) => time.isAtSameMomentAs(current),
      );

      final status = isBlocked
          ? SlotStatus.blocked
          : isTaken
          ? SlotStatus.taken
          : SlotStatus.available;

      slots.add(
        DtoAppointmentSlot(
          startTime: current,
          endTime: slotEnd,
          status: status,
        ),
      );

      current = slotEnd;
    }

    return slots;
  }

  static List<DtoAppointmentSlot> generateForDate({
    required DateTime date,
    required List<DtoOfficeHour> officeHours,
    required int slotDuration,
    bool isBlocked = false,
    List<DateTime> takenStartTimes = const [],
  }) {
    final day = date.weekday % 7;

    final matchingHours = officeHours.where((hour) => hour.day == day);

    final slots = <DtoAppointmentSlot>[];

    for (final hour in matchingHours) {
      slots.addAll(
        generate(
          date: date,
          officeHour: hour,
          slotDuration: slotDuration,
          isBlocked: isBlocked,
          takenStartTimes: takenStartTimes,
        ),
      );
    }

    slots.sort((a, b) => a.startTime.compareTo(b.startTime));

    return slots;
  }

  static DateTime parseTime(DateTime date, String time) {
    final parts = time.split(":");

    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
      parts.length > 2 ? int.parse(parts[2]) : 0,
    );
  }
}
