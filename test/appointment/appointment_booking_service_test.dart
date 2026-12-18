import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_service.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/Appointment/Data/professor_mock_data.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/user_type.dart';

void main() {
  DtoProf professor(String id) {
    return ProfessorMockData.getProfessors().firstWhere(
      (prof) => prof.id == id,
    );
  }

  Future<DtoAppointmentSlot> findSlot(DtoProf prof, SlotStatus status) async {
    final slots = await AppointmentSlotService.getUpcomingSlots(
      professorId: prof.id,
      slotDuration: prof.slotDuration,
    );

    return slots.firstWhere((slot) => slot.status == status);
  }

  test('Returns only appointments belonging to the user', () async {
    final appointments = await AppointmentService.getAppointmentsForUser(
      userId: "mock-student-01",
      userType: enUserType.student,
    );

    expect(appointments.length, 15);
    expect(
      appointments.every(
        (appointment) => appointment.userId == "mock-student-01",
      ),
      isTrue,
    );

    final otherUser = await AppointmentService.getAppointmentsForUser(
      userId: "unknown-user",
      userType: enUserType.student,
    );

    expect(otherUser, isEmpty);
  });

  test('Student books a slot and it becomes taken', () async {
    final prof = professor("P001");
    final slot = await findSlot(prof, SlotStatus.available);

    final appointment = await AppointmentService.bookGeneralAppointment(
      userId: "test-student",
      userType: enUserType.student,
      professor: prof,
      slot: slot,
      reason: "Course question",
    );

    expect(appointment.status, AppointmentStatus.confirmed);
    expect(appointment.userId, "test-student");
    expect(appointment.meetingType, MeetingType.general);
    expect(appointment.endTime, slot.endTime);

    final slots = await AppointmentSlotService.getSlotsForDate(
      professorId: prof.id,
      date: slot.startTime,
      slotDuration: prof.slotDuration,
    );

    expect(
      slots.firstWhere((item) => item.startTime == slot.startTime).status,
      SlotStatus.taken,
    );

    final bookings = await AppointmentService.getAppointmentsForUser(
      userId: "test-student",
      userType: enUserType.student,
    );

    expect(bookings.any((item) => item.id == appointment.id), isTrue);
  });

  test('Guest can book a general appointment', () async {
    final prof = professor("P005");
    final slot = await findSlot(prof, SlotStatus.available);

    final appointment = await AppointmentService.bookGeneralAppointment(
      userId: "test-guest",
      userType: enUserType.guest,
      professor: prof,
      slot: slot,
    );

    expect(appointment.meetingType, MeetingType.general);
    expect(appointment.status, AppointmentStatus.confirmed);
  });

  test('Prevents two simultaneous bookings of the same slot', () async {
    final prof = professor("P001");
    final slot = await findSlot(prof, SlotStatus.available);

    Future<bool> tryBooking(String userId) async {
      try {
        await AppointmentService.bookGeneralAppointment(
          userId: userId,
          userType: enUserType.student,
          professor: prof,
          slot: slot,
        );
        return true;
      } on StateError {
        return false;
      }
    }

    final results = await Future.wait([
      tryBooking("student-A"),
      tryBooking("student-B"),
    ]);

    expect(results.where((result) => result).length, 1);
    expect(results.where((result) => !result).length, 1);
  });

  test('Rejects a taken slot', () async {
    final prof = professor("P001");
    final slot = await findSlot(prof, SlotStatus.taken);

    await expectLater(
      AppointmentService.bookGeneralAppointment(
        userId: "test-student",
        userType: enUserType.student,
        professor: prof,
        slot: slot,
      ),
      throwsStateError,
    );
  });

  test('Rejects a blocked slot', () async {
    final prof = professor("P002");
    final slot = await findSlot(prof, SlotStatus.blocked);

    await expectLater(
      AppointmentService.bookGeneralAppointment(
        userId: "test-student",
        userType: enUserType.student,
        professor: prof,
        slot: slot,
      ),
      throwsStateError,
    );
  });

  test('Professor cannot book appointments', () async {
    final prof = professor("P001");
    final slot = await findSlot(prof, SlotStatus.available);

    await expectLater(
      AppointmentService.bookGeneralAppointment(
        userId: "P002",
        userType: enUserType.professor,
        professor: prof,
        slot: slot,
      ),
      throwsStateError,
    );
  });

  test('Rejects a past appointment', () async {
    final prof = professor("P001");
    final start = DateTime.now().subtract(const Duration(days: 1));

    final slot = DtoAppointmentSlot(
      startTime: start,
      endTime: start.add(const Duration(minutes: 10)),
      status: SlotStatus.available,
    );

    await expectLater(
      AppointmentService.bookGeneralAppointment(
        userId: "test-student",
        userType: enUserType.student,
        professor: prof,
        slot: slot,
      ),
      throwsStateError,
    );
  });
  test('Student books a project meeting linked to a team', () async {
    final prof = professor("P001");
    final slot = await findSlot(prof, SlotStatus.available);

    final appointment = await AppointmentService.bookProjectAppointment(
      userId: "mock-student-01",
      userType: enUserType.student,
      professor: prof,
      slot: slot,
      teamId: "mock-team-01",
    );

    expect(appointment.status, AppointmentStatus.confirmed);
    expect(appointment.meetingType, MeetingType.project);
    expect(appointment.teamId, "mock-team-01");
  });

  test('Rejects unauthorized project bookings', () async {
    final prof = professor("P001");
    final slot = await findSlot(prof, SlotStatus.available);

    await expectLater(
      AppointmentService.bookProjectAppointment(
        userId: "mock-guest-01",
        userType: enUserType.guest,
        professor: prof,
        slot: slot,
        teamId: "mock-team-01",
      ),
      throwsStateError,
    );

    await expectLater(
      AppointmentService.bookProjectAppointment(
        userId: "mock-student-01",
        userType: enUserType.student,
        professor: prof,
        slot: slot,
        teamId: "mock-team-02",
      ),
      throwsStateError,
    );
  });
}
