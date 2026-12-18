import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_service.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_mock_data.dart';
import 'package:appointments_projects_app/Appointment/Data/professor_mock_data.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/models/user_type.dart';

void main() {
  final professor = ProfessorMockData.getProfessors().firstWhere(
    (prof) => prof.id == "P001",
  );

  Future<DtoAppointment> bookAppointment(
    String userId, {
    enUserType userType = enUserType.student,
  }) async {
    final slots = await AppointmentSlotService.getUpcomingSlots(
      professorId: professor.id,
      slotDuration: professor.slotDuration,
    );

    final slot = slots.firstWhere(
      (item) =>
          item.status == SlotStatus.available &&
          item.startTime.isAfter(
            DateTime.now().add(const Duration(minutes: 1)),
          ),
    );

    return AppointmentService.bookGeneralAppointment(
      userId: userId,
      userType: userType,
      professor: professor,
      slot: slot,
      reason: "Course inquiry",
      note: "Test note",
    );
  }

  Future<DtoAppointmentSlot> getSlot(DtoAppointment appointment) async {
    final slots = await AppointmentSlotService.getSlotsForDate(
      professorId: professor.id,
      date: appointment.startTime,
      slotDuration: professor.slotDuration,
    );

    return slots.singleWhere(
      (slot) =>
          slot.startTime == appointment.startTime &&
          slot.endTime == appointment.endTime,
    );
  }

  test('Student cancels an appointment and releases its slot', () async {
    final appointment = await bookAppointment("cancel-student");

    expect((await getSlot(appointment)).status, SlotStatus.taken);

    final cancelled = await AppointmentService.cancelAppointment(
      appointmentId: appointment.id,
      userId: "cancel-student",
      userType: enUserType.student,
    );

    expect(cancelled.toJson(), {
      ...appointment.toJson(),
      "status": "cancelled",
    });

    final saved = AppointmentMockData.getAppointments().singleWhere(
      (item) => item.id == appointment.id,
    );

    expect(saved.status, AppointmentStatus.cancelled);

    final releasedSlot = await getSlot(cancelled);

    expect(releasedSlot.status, SlotStatus.available);

    final newAppointment = await AppointmentService.bookGeneralAppointment(
      userId: "another-student",
      userType: enUserType.student,
      professor: professor,
      slot: releasedSlot,
    );

    expect(newAppointment.status, AppointmentStatus.confirmed);
    expect(newAppointment.id, isNot(appointment.id));
  });

  test('Guest can cancel an appointment', () async {
    final appointment = await bookAppointment(
      "cancel-guest",
      userType: enUserType.guest,
    );

    final cancelled = await AppointmentService.cancelAppointment(
      appointmentId: appointment.id,
      userId: "cancel-guest",
      userType: enUserType.guest,
    );

    expect(cancelled.status, AppointmentStatus.cancelled);
    expect((await getSlot(cancelled)).status, SlotStatus.available);
  });

  test('User cannot cancel another user appointment', () async {
    final appointment = await bookAppointment("owner-student");

    await expectLater(
      AppointmentService.cancelAppointment(
        appointmentId: appointment.id,
        userId: "different-student",
        userType: enUserType.student,
      ),
      throwsStateError,
    );

    expect((await getSlot(appointment)).status, SlotStatus.taken);
  });

  test('Professor cannot use student or guest cancellation', () async {
    final appointment = await bookAppointment("test-student");

    await expectLater(
      AppointmentService.cancelAppointment(
        appointmentId: appointment.id,
        userId: professor.id,
        userType: enUserType.professor,
      ),
      throwsStateError,
    );
  });

  test('Appointment cannot be cancelled twice', () async {
    final appointment = await bookAppointment("repeat-student");

    await AppointmentService.cancelAppointment(
      appointmentId: appointment.id,
      userId: "repeat-student",
      userType: enUserType.student,
    );

    await expectLater(
      AppointmentService.cancelAppointment(
        appointmentId: appointment.id,
        userId: "repeat-student",
        userType: enUserType.student,
      ),
      throwsStateError,
    );
  });

  test('Past confirmed appointment cannot be cancelled', () async {
    final start = DateTime.now().subtract(const Duration(days: 1));

    final nextId =
        AppointmentMockData.getAppointments().fold<int>(
          0,
          (maxId, item) => item.id > maxId ? item.id : maxId,
        ) +
        1;

    final appointment = DtoAppointment(
      id: nextId,
      professorId: professor.id,
      professorName: professor.name,
      reason: "Past appointment",
      userId: "past-student",
      startTime: start,
      endTime: start.add(Duration(minutes: professor.slotDuration)),
      location: professor.officeLocation,
      status: AppointmentStatus.confirmed,
    );

    AppointmentMockData.addAppointment(appointment);

    await expectLater(
      AppointmentService.cancelAppointment(
        appointmentId: appointment.id,
        userId: "past-student",
        userType: enUserType.student,
      ),
      throwsStateError,
    );
  });
  test('Professor cancels own appointment with a reason', () async {
    final appointment = await bookAppointment("professor-cancel-student");

    final cancelled = await AppointmentService.cancelProfessorAppointment(
      appointmentId: appointment.id,
      userId: professor.id,
      userType: enUserType.professor,
      cancellationReason: "Department meeting",
    );

    expect(cancelled.status, AppointmentStatus.cancelled);
    expect(cancelled.cancellationReason, "Department meeting");
    expect(cancelled.reason, appointment.reason);
    expect((await getSlot(cancelled)).status, SlotStatus.available);
  });

  test('Professor must provide cancellation reason', () async {
    final appointment = await bookAppointment("reason-test-student");

    await expectLater(
      AppointmentService.cancelProfessorAppointment(
        appointmentId: appointment.id,
        userId: professor.id,
        userType: enUserType.professor,
        cancellationReason: "   ",
      ),
      throwsStateError,
    );

    expect((await getSlot(appointment)).status, SlotStatus.taken);
  });

  test('Professor cannot cancel another professor appointment', () async {
    final appointment = await bookAppointment("ownership-test-student");

    await expectLater(
      AppointmentService.cancelProfessorAppointment(
        appointmentId: appointment.id,
        userId: "P002",
        userType: enUserType.professor,
        cancellationReason: "Unavailable",
      ),
      throwsStateError,
    );

    expect((await getSlot(appointment)).status, SlotStatus.taken);
  });
}
