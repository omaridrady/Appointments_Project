import 'package:appointments_projects_app/Appointment/Data/appointment_mock_data.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/Appointment/Data/project_team_mock_data.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class AppointmentService {
  static Future<List<DtoAppointment>> getAppointments() async {
    await Future.delayed(const Duration(milliseconds: 800));

    return AppointmentMockData.getAppointments();
  }

  static Future<List<DtoAppointment>> getAppointmentsForUser({
    required String userId,
    required enUserType userType,
  }) async {
    final appointments = await getAppointments();

    if (userId.trim().isEmpty) {
      return [];
    }

    return appointments.where((appointment) {
      if (userType == enUserType.professor) {
        return appointment.professorId == userId;
      }

      return appointment.userId == userId;
    }).toList();
  }

  static Future<DtoAppointment> bookGeneralAppointment({
    required String userId,
    required enUserType userType,
    required DtoProf professor,
    required DtoAppointmentSlot slot,
    String reason = "",
    String? note,
  }) {
    return _bookAppointment(
      userId: userId,
      userType: userType,
      professor: professor,
      slot: slot,
      meetingType: MeetingType.general,
      reason: reason,
      note: note,
    );
  }

  static Future<DtoAppointment> bookProjectAppointment({
    required String userId,
    required enUserType userType,
    required DtoProf professor,
    required DtoAppointmentSlot slot,
    required String teamId,
    String reason = "",
    String? note,
  }) {
    return _bookAppointment(
      userId: userId,
      userType: userType,
      professor: professor,
      slot: slot,
      meetingType: MeetingType.project,
      teamId: teamId,
      reason: reason,
      note: note,
    );
  }

  static Future<DtoAppointment> _bookAppointment({
    required String userId,
    required enUserType userType,
    required DtoProf professor,
    required DtoAppointmentSlot slot,
    required MeetingType meetingType,
    String? teamId,
    String reason = "",
    String? note,
  }) async {
    if (userType == enUserType.professor) {
      throw StateError("Professors cannot book appointments");
    }

    if (userId.trim().isEmpty) {
      throw StateError("Invalid user");
    }

    if (meetingType == MeetingType.project) {
      if (userType != enUserType.student) {
        throw StateError("Only students can book project meetings");
      }

      final teams = ProjectTeamMockData.getTeamsForStudent(
        userId: userId,
        professorId: professor.id,
      );

      if (!teams.any((team) => team.id == teamId)) {
        throw StateError("Invalid project team");
      }
    }

    final now = DateTime.now();

    final bookingEnd = DateTime(
      now.year,
      now.month,
      now.day + AppointmentSlotService.bookingWindowDays + 1,
    );

    if (!slot.startTime.isAfter(now) || !slot.startTime.isBefore(bookingEnd)) {
      throw StateError("Appointment is outside the booking period");
    }

    final slots = await AppointmentSlotService.getSlotsForDate(
      professorId: professor.id,
      date: slot.startTime,
      slotDuration: professor.slotDuration,
    );

    final isAvailable = slots.any(
      (item) =>
          item.startTime == slot.startTime &&
          item.endTime == slot.endTime &&
          item.status == SlotStatus.available,
    );

    if (!isAvailable || !slot.startTime.isAfter(DateTime.now())) {
      throw StateError("This appointment is no longer available");
    }

    final appointments = AppointmentMockData.getAppointments();

    final hasConflict = appointments.any((appointment) {
      if (appointment.professorId != professor.id ||
          appointment.status != AppointmentStatus.confirmed) {
        return false;
      }

      final existingEnd =
          appointment.endTime ??
          appointment.startTime.add(Duration(minutes: professor.slotDuration));

      return appointment.startTime.isBefore(slot.endTime) &&
          slot.startTime.isBefore(existingEnd);
    });

    if (hasConflict) {
      throw StateError("This appointment is already booked");
    }

    final nextId =
        appointments.fold<int>(
          0,
          (maxId, appointment) =>
              appointment.id > maxId ? appointment.id : maxId,
        ) +
        1;

    final appointment = DtoAppointment(
      id: nextId,
      professorId: professor.id,
      professorName: professor.name,
      reason: reason.trim().isEmpty
          ? (meetingType == MeetingType.project
                ? "Project meeting"
                : "General meeting")
          : reason.trim(),
      note: note == null || note.trim().isEmpty ? null : note.trim(),
      startTime: slot.startTime,
      endTime: slot.endTime,
      location: professor.officeLocation,
      status: AppointmentStatus.confirmed,
      userId: userId,
      attendeeType: userType,
      meetingType: meetingType,
      teamId: teamId,
    );

    AppointmentMockData.addAppointment(appointment);

    return appointment;
  }

  static Future<DtoAppointment> cancelAppointment({
    required int appointmentId,
    required String userId,
    required enUserType userType,
  }) async {
    if (userType == enUserType.professor) {
      throw StateError("Professors must use professor cancellation");
    }

    if (userId.trim().isEmpty) {
      throw StateError("Invalid user");
    }

    final appointments = AppointmentMockData.getAppointments();

    final index = appointments.indexWhere(
      (appointment) =>
          appointment.id == appointmentId && appointment.userId == userId,
    );

    if (index == -1) {
      throw StateError("Appointment not found");
    }

    final appointment = appointments[index];

    if (appointment.status != AppointmentStatus.confirmed) {
      throw StateError("Only confirmed appointments can be cancelled");
    }

    if (!appointment.startTime.isAfter(DateTime.now())) {
      throw StateError("Past appointments cannot be cancelled");
    }

    final cancelledAppointment = appointment.withStatus(
      AppointmentStatus.cancelled,
    );

    AppointmentMockData.updateAppointment(cancelledAppointment);

    return cancelledAppointment;
  }

  static Future<DtoAppointment> cancelProfessorAppointment({
    required int appointmentId,
    required String userId,
    required enUserType userType,
    required String cancellationReason,
  }) async {
    if (userType != enUserType.professor) {
      throw StateError("Only professors can use this action");
    }

    if (userId.trim().isEmpty) {
      throw StateError("Invalid professor");
    }

    final reason = cancellationReason.trim();

    if (reason.isEmpty) {
      throw StateError("Cancellation reason is required");
    }

    final appointments = AppointmentMockData.getAppointments();

    final index = appointments.indexWhere(
      (appointment) =>
          appointment.id == appointmentId && appointment.professorId == userId,
    );

    if (index == -1) {
      throw StateError("Appointment not found");
    }

    final appointment = appointments[index];

    if (appointment.status != AppointmentStatus.confirmed) {
      throw StateError("Only confirmed appointments can be cancelled");
    }

    if (!appointment.startTime.isAfter(DateTime.now())) {
      throw StateError("Past appointments cannot be cancelled");
    }

    final cancelledAppointment = appointment.withStatus(
      AppointmentStatus.cancelled,
      cancellationReason: reason,
    );

    AppointmentMockData.updateAppointment(cancelledAppointment);

    return cancelledAppointment;
  }

  static Future<DtoAppointment> markAttendance({
    required int appointmentId,
    required String userId,
    required enUserType userType,
    required AppointmentStatus status,
  }) async {
    if (userType != enUserType.professor) {
      throw StateError("Only professors can mark attendance");
    }

    if (status != AppointmentStatus.attended &&
        status != AppointmentStatus.noShow) {
      throw StateError("Invalid attendance status");
    }

    final appointments = AppointmentMockData.getAppointments();

    final index = appointments.indexWhere(
      (appointment) =>
          appointment.id == appointmentId && appointment.professorId == userId,
    );

    if (index == -1) {
      throw StateError("Appointment not found");
    }

    final appointment = appointments[index];

    if (appointment.status != AppointmentStatus.confirmed) {
      throw StateError("Attendance has already been resolved");
    }

    if (appointment.startTime.isAfter(DateTime.now())) {
      throw StateError("Appointment has not started yet");
    }

    final updatedAppointment = appointment.withStatus(status);

    AppointmentMockData.updateAppointment(updatedAppointment);

    return updatedAppointment;
  }

  static int getStudentNoShowCount(String studentId) {
    return AppointmentMockData.getAppointments()
        .where(
          (appointment) =>
              appointment.userId == studentId &&
              appointment.attendeeType == enUserType.student &&
              appointment.status == AppointmentStatus.noShow,
        )
        .length;
  }
}
