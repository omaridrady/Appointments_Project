import 'package:appointments_projects_app/Appointment/Data/office_hour_mock_data.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';

class AppointmentMockData {
  static final List<DtoAppointment> _appointments = _createAppointments();

  static List<DtoAppointment> getAppointments() {
    return List<DtoAppointment>.unmodifiable(_appointments);
  }

  static void addAppointment(DtoAppointment appointment) {
    if (_appointments.any((item) => item.id == appointment.id)) {
      throw StateError("Appointment ID already exists");
    }

    _appointments.add(appointment);
  }

  static void updateAppointment(DtoAppointment appointment) {
    final index = _appointments.indexWhere((item) => item.id == appointment.id);

    if (index == -1) {
      throw StateError("Appointment not found");
    }

    _appointments[index] = appointment;
  }

  static List<DtoAppointment> _createAppointments() {
    final now = DateTime.now();

    DateTime upcoming(int day, int hour, int minute, {int weeksAhead = 0}) {
      final date = OfficeHourMockData.nextDateForDay(
        day,
        weeksAhead: weeksAhead,
        from: now,
      );

      return DateTime(date.year, date.month, date.day, hour, minute);
    }

    DateTime past(int day, int hour, int minute, {int weeksAgo = 0}) {
      int daysSince = (now.weekday % 7 - day + 7) % 7;

      if (daysSince == 0) {
        daysSince = 7;
      }

      return DateTime(
        now.year,
        now.month,
        now.day - daysSince - (weeksAgo * 7),
        hour,
        minute,
      );
    }

    return [
      DtoAppointment(
        id: 1,
        professorId: "P001",
        professorName: "Dr. Amjad Hudaib",
        reason: "Course project",
        startTime: upcoming(2, 11, 20),
        userId: "mock-student-01",
        endTime: upcoming(2, 11, 20).add(const Duration(minutes: 10)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.confirmed,
      ),
      DtoAppointment(
        id: 2,
        professorId: "P002",
        professorName: "Dr. Hamad Al-Sawalqah",
        reason: "Lecture clarification",
        startTime: upcoming(3, 10, 20, weeksAhead: 1),
        userId: "mock-student-01",
        endTime: upcoming(
          3,
          10,
          20,
          weeksAhead: 1,
        ).add(const Duration(minutes: 10)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.confirmed,
      ),
      DtoAppointment(
        id: 3,
        professorId: "P003",
        professorName: "Dr. Abdelbaset Assaf",
        reason: "Graduation project",
        startTime: upcoming(4, 12, 0),
        userId: "mock-student-01",
        endTime: upcoming(4, 12, 0).add(const Duration(minutes: 20)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.confirmed,
      ),
      DtoAppointment(
        id: 4,
        professorId: "P004",
        professorName: "Dr. Bashar Al-Shboul",
        reason: "Exam review",
        startTime: past(1, 10, 15),
        userId: "mock-student-01",
        endTime: past(1, 10, 15).add(const Duration(minutes: 15)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.attended,
      ),
      DtoAppointment(
        id: 5,
        professorId: "P005",
        professorName: "Dr. Tahani Alkhatib",
        reason: "Grade inquiry",
        startTime: upcoming(4, 9, 45),
        userId: "mock-student-01",
        endTime: upcoming(4, 9, 45).add(const Duration(minutes: 15)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.cancelled,
      ),
      DtoAppointment(
        id: 6,
        professorId: "P004",
        professorName: "Dr. Bashar Al-Shboul",
        reason: "Course question",
        startTime: upcoming(1, 10, 30, weeksAhead: 1),
        userId: "mock-student-01",
        endTime: upcoming(
          1,
          10,
          30,
          weeksAhead: 1,
        ).add(const Duration(minutes: 15)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.confirmed,
      ),
      DtoAppointment(
        id: 7,
        professorId: "P005",
        professorName: "Dr. Tahani Alkhatib",
        reason: "Course project",
        startTime: upcoming(4, 10, 0),
        userId: "mock-student-01",
        endTime: upcoming(4, 10, 0).add(const Duration(minutes: 15)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.confirmed,
      ),
      DtoAppointment(
        id: 8,
        professorId: "P001",
        professorName: "Dr. Amjad Hudaib",
        reason: "Academic advising",
        startTime: upcoming(4, 10, 40, weeksAhead: 1),
        userId: "mock-student-01",
        endTime: upcoming(
          4,
          10,
          40,
          weeksAhead: 1,
        ).add(const Duration(minutes: 10)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.confirmed,
      ),
      DtoAppointment(
        id: 9,
        professorId: "P003",
        professorName: "Dr. Abdelbaset Assaf",
        reason: "Graduation project",
        startTime: upcoming(4, 12, 20, weeksAhead: 2),
        userId: "mock-student-01",
        endTime: upcoming(
          4,
          12,
          20,
          weeksAhead: 2,
        ).add(const Duration(minutes: 20)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.confirmed,
      ),
      DtoAppointment(
        id: 10,
        professorId: "P002",
        professorName: "Dr. Hamad Al-Sawalqah",
        reason: "Exam review",
        startTime: past(3, 10, 0),
        userId: "mock-student-01",
        endTime: past(3, 10, 0).add(const Duration(minutes: 10)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.attended,
      ),
      DtoAppointment(
        id: 11,
        professorId: "P001",
        professorName: "Dr. Amjad Hudaib",
        reason: "Lecture clarification",
        startTime: past(2, 11, 40),
        userId: "mock-student-01",
        endTime: past(2, 11, 40).add(const Duration(minutes: 10)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.attended,
      ),
      DtoAppointment(
        id: 12,
        professorId: "P005",
        professorName: "Dr. Tahani Alkhatib",
        reason: "Grade inquiry",
        startTime: past(4, 10, 15, weeksAgo: 1),
        userId: "mock-student-01",
        endTime: past(4, 10, 15, weeksAgo: 1).add(const Duration(minutes: 15)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.noShow,
      ),
      DtoAppointment(
        id: 13,
        professorId: "P003",
        professorName: "Dr. Abdelbaset Assaf",
        reason: "Graduation project",
        startTime: past(4, 12, 40, weeksAgo: 1),
        userId: "mock-student-01",
        endTime: past(4, 12, 40, weeksAgo: 1).add(const Duration(minutes: 20)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.attended,
      ),
      DtoAppointment(
        id: 14,
        professorId: "P004",
        professorName: "Dr. Bashar Al-Shboul",
        reason: "General inquiry",
        startTime: past(1, 10, 30),
        userId: "mock-student-01",
        endTime: past(1, 10, 30).add(const Duration(minutes: 15)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.cancelled,
      ),
      DtoAppointment(
        id: 15,
        professorId: "P002",
        professorName: "Dr. Hamad Al-Sawalqah",
        reason: "Course question",
        startTime: upcoming(3, 10, 40, weeksAhead: 1),
        userId: "mock-student-01",
        endTime: upcoming(
          3,
          10,
          40,
          weeksAhead: 1,
        ).add(const Duration(minutes: 10)),
        location: "IT School - Professor's Office",
        status: AppointmentStatus.cancelled,
      ),
    ];
  }
}
