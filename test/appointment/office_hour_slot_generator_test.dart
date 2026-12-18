import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/Data/office_hour_slot_generator.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';

void main() {
  final date = DateTime(2026, 12, 20); // Sunday

  DtoOfficeHour officeHour({
    int day = 0,
    String start = '10:00:00',
    String end = '11:00:00',
  }) {
    return DtoOfficeHour(id: 1, day: day, startTime: start, endTime: end);
  }

  List<int> durations(List<DtoAppointmentSlot> slots) {
    return slots
        .map((slot) => slot.endTime.difference(slot.startTime).inMinutes)
        .toList();
  }

  group('OfficeHourSlotGenerator', () {
    test('Generates equal slots', () {
      final slots = OfficeHourSlotGenerator.generate(
        date: date,
        officeHour: officeHour(),
        slotDuration: 20,
      );

      expect(durations(slots), [20, 20, 20]);
      expect(slots.first.startTime, DateTime(2026, 12, 20, 10));
      expect(slots.last.endTime, DateTime(2026, 12, 20, 11));
      expect(
        slots.every((slot) => slot.status == SlotStatus.available),
        isTrue,
      );
    });

    test('Generates a shorter final slot', () {
      final slots = OfficeHourSlotGenerator.generate(
        date: date,
        officeHour: officeHour(),
        slotDuration: 25,
      );

      expect(durations(slots), [25, 25, 10]);
    });

    test('Accepts exactly five remaining minutes', () {
      final slots = OfficeHourSlotGenerator.generate(
        date: date,
        officeHour: officeHour(end: '10:55:00'),
        slotDuration: 25,
      );

      expect(durations(slots), [25, 25, 5]);
    });

    test('Ignores remaining time under five minutes', () {
      final slots = OfficeHourSlotGenerator.generate(
        date: date,
        officeHour: officeHour(),
        slotDuration: 29,
      );

      expect(durations(slots), [29, 29]);
    });

    test('Handles office hours shorter than slot duration', () {
      final slots = OfficeHourSlotGenerator.generate(
        date: date,
        officeHour: officeHour(end: '10:10:00'),
        slotDuration: 25,
      );

      expect(durations(slots), [10]);
    });

    test('Marks booked slots as taken', () {
      final slots = OfficeHourSlotGenerator.generate(
        date: date,
        officeHour: officeHour(),
        slotDuration: 20,
        takenStartTimes: [DateTime(2026, 12, 20, 10, 20)],
      );

      expect(slots[0].status, SlotStatus.available);
      expect(slots[1].status, SlotStatus.taken);
      expect(slots[2].status, SlotStatus.available);
    });

    test('Blocked status has priority over taken', () {
      final slots = OfficeHourSlotGenerator.generate(
        date: date,
        officeHour: officeHour(),
        slotDuration: 20,
        isBlocked: true,
        takenStartTimes: [DateTime(2026, 12, 20, 10, 20)],
      );

      expect(slots.every((slot) => slot.status == SlotStatus.blocked), isTrue);
    });

    test('Returns empty list when there are no office hours', () {
      final slots = OfficeHourSlotGenerator.generateForDate(
        date: date,
        officeHours: [],
        slotDuration: 20,
      );

      expect(slots, isEmpty);
    });

    test('Ignores office hours on different weekdays', () {
      final slots = OfficeHourSlotGenerator.generateForDate(
        date: date,
        officeHours: [officeHour(day: 1)],
        slotDuration: 20,
      );

      expect(slots, isEmpty);
    });

    test('Generates and sorts multiple office hours', () {
      final slots = OfficeHourSlotGenerator.generateForDate(
        date: date,
        officeHours: [
          officeHour(start: '12:00:00', end: '13:00:00'),
          officeHour(),
        ],
        slotDuration: 30,
      );

      expect(slots.length, 4);
      expect(slots.first.startTime, DateTime(2026, 12, 20, 10));
      expect(slots.last.endTime, DateTime(2026, 12, 20, 13));
    });

    test('Rejects invalid slot durations', () {
      for (final duration in [-10, 0, 4]) {
        expect(
          () => OfficeHourSlotGenerator.generate(
            date: date,
            officeHour: officeHour(),
            slotDuration: duration,
          ),
          throwsArgumentError,
        );
      }
    });
  });
}
