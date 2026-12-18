import 'package:appointments_projects_app/Appointment/Data/appointment_mock_data.dart';
import 'package:appointments_projects_app/Appointment/Data/office_hour_mock_data.dart';
import 'package:appointments_projects_app/Appointment/Data/office_hour_slot_generator.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';

class AppointmentSlotService {
  static const int bookingWindowDays = 14;

  static Future<List<DtoAppointmentSlot>> getSlotsForDate({
    required String professorId,
    required DateTime date,
    required int slotDuration,
  }) async {
    final now = DateTime.now();

    final officeHours = OfficeHourMockData.getOfficeHours(professorId);

    final blockedDates = OfficeHourMockData.getBlockedDates(professorId);

    final isBlocked = blockedDates.any(
      (blockedDate) => _isSameDate(blockedDate, date),
    );

    final takenStartTimes = AppointmentMockData.getAppointments()
        .where(
          (appointment) =>
              appointment.professorId == professorId &&
              appointment.status == AppointmentStatus.confirmed &&
              _isSameDate(appointment.startTime, date),
        )
        .map((appointment) => appointment.startTime)
        .toList();

    final slots = OfficeHourSlotGenerator.generateForDate(
      date: date,
      officeHours: officeHours,
      slotDuration: slotDuration,
      isBlocked: isBlocked,
      takenStartTimes: takenStartTimes,
    );

    return slots.where((slot) => slot.startTime.isAfter(now)).toList();
  }

  static Future<DateTime?> getNextAvailableSlot({
    required String professorId,
    required int slotDuration,
  }) async {
    final now = DateTime.now();

    for (int i = 0; i <= bookingWindowDays; i++) {
      final date = DateTime(now.year, now.month, now.day + i);

      final slots = await getSlotsForDate(
        professorId: professorId,
        date: date,
        slotDuration: slotDuration,
      );

      for (final slot in slots) {
        if (slot.status == SlotStatus.available) {
          return slot.startTime;
        }
      }
    }

    return null;
  }

  static Future<List<DtoAppointmentSlot>> getUpcomingSlots({
    required String professorId,
    required int slotDuration,
  }) async {
    final now = DateTime.now();

    final slots = <DtoAppointmentSlot>[];

    for (int i = 0; i <= bookingWindowDays; i++) {
      final date = DateTime(now.year, now.month, now.day + i);

      slots.addAll(
        await getSlotsForDate(
          professorId: professorId,
          date: date,
          slotDuration: slotDuration,
        ),
      );
    }

    return slots;
  }

  static bool _isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}
