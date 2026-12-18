import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/Theme/app_theme.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/appointment_screen.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_mock_data.dart';
import 'package:appointments_projects_app/Appointment/Data/professor_mock_data.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

void main() {
  final professor = ProfessorMockData.getProfessors().firstWhere(
    (item) => item.id == "P001",
  );

  final now = DateTime.now();

  final currentMinute = DateTime(
    now.year,
    now.month,
    now.day,
    now.hour,
    now.minute,
  );

  for (int i = 0; i < 2; i++) {
    final start = currentMinute.subtract(Duration(minutes: i * 15));

    AppointmentMockData.addAppointment(
      DtoAppointment(
        id: 1001 + i,
        professorId: professor.id,
        professorName: professor.name,
        reason: "Course inquiry",
        startTime: start,
        endTime: start.add(Duration(minutes: professor.slotDuration)),
        location: professor.officeLocation,
        userId: "mock-student-0${i + 1}",
        attendeeType: enUserType.student,
        status: AppointmentStatus.confirmed,
      ),
    );
  }

  runApp(
    MaterialApp(
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        body: Padding(
          padding: EdgeInsets.only(top: 10, right: 16, left: 16),
          child: AppointmentScreen(
            userType: enUserType.student,
            userId: "mock-student-01",
          ),
        ),
      ),
    ),
  );
}
