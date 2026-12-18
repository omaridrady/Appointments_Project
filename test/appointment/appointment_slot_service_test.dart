import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/Appointment/Data/office_hour_mock_data.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';

void main() {
  SlotStatus statusAt(List<DtoAppointmentSlot> slots, int hour, int minute) {
    return slots
        .singleWhere(
          (slot) =>
              slot.startTime.hour == hour && slot.startTime.minute == minute,
        )
        .status;
  }

  group('AppointmentSlotService', () {
    test('Marks confirmed appointments as taken', () async {
      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P001",
        date: OfficeHourMockData.nextDateForDay(2),
        slotDuration: 10,
      );

      expect(slots.length, 6);
      expect(statusAt(slots, 11, 20), SlotStatus.taken);
      expect(statusAt(slots, 11, 30), SlotStatus.available);
    });

    test('Cancelled appointments remain available', () async {
      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P005",
        date: OfficeHourMockData.nextDateForDay(4),
        slotDuration: 15,
      );

      expect(statusAt(slots, 9, 45), SlotStatus.available);
      expect(statusAt(slots, 10, 0), SlotStatus.taken);
    });

    test('Blocks Hamad office hours on the blocked date', () async {
      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P002",
        date: OfficeHourMockData.nextDateForDay(3),
        slotDuration: 10,
      );

      expect(slots.length, 6);
      expect(slots.every((slot) => slot.status == SlotStatus.blocked), isTrue);
    });

    test('Blocks Bashar office hours on the blocked date', () async {
      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P004",
        date: OfficeHourMockData.nextDateForDay(1),
        slotDuration: 15,
      );

      expect(slots.length, 4);
      expect(slots.every((slot) => slot.status == SlotStatus.blocked), isTrue);
    });

    test('Blocking a date does not block the following week', () async {
      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P002",
        date: OfficeHourMockData.nextDateForDay(3, weeksAhead: 1),
        slotDuration: 10,
      );

      expect(statusAt(slots, 10, 0), SlotStatus.available);
      expect(statusAt(slots, 10, 20), SlotStatus.taken);
      expect(statusAt(slots, 10, 40), SlotStatus.available);
    });

    test('Returns empty list for professor without office hours', () async {
      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P006",
        date: OfficeHourMockData.nextDateForDay(2),
        slotDuration: 20,
      );

      expect(slots, isEmpty);
    });

    test('Excludes past slots', () async {
      final date = OfficeHourMockData.nextDateForDay(2);

      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P001",
        date: DateTime(date.year, date.month, date.day - 14),
        slotDuration: 10,
      );

      expect(slots, isEmpty);
    });

    test('Appointments of other professors do not affect slots', () async {
      final slots = await AppointmentSlotService.getSlotsForDate(
        professorId: "P001",
        date: OfficeHourMockData.nextDateForDay(4),
        slotDuration: 10,
      );

      expect(statusAt(slots, 10, 0), SlotStatus.available);
    });
  });
}
