import 'package:appointments_projects_app/Appointment/View/Widgets/booking_purpose_dialog.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_event.dart';
import 'package:appointments_projects_app/Profile/View/Screens/profile_screen.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

Map<String, dynamic> hour(int id, {int day = 1}) => {
  "id": id,
  "day": day,
  "startTime": "09:00:00",
  "endTime": "10:00:00",
};

void main() {
  const hours = "/User/prof/prof-1/officehours";
  const dates = "/User/prof/prof-1/blockeddates";
  const skills = "/User/student/student-1/skills";

  FakeApi professorApi() => FakeApi()
    ..on("GET /User/prof/prof-1", {
      "id": "prof-1",
      "name": "Dr. Ahmad",
      "slotDuration": 20,
      "officeLocation": "Room 5",
      "educationLevel": "Professor",
    })
    ..on("GET $hours", [hour(1)])
    ..on("GET $dates", [])
    ..on("GET /Appointments/prof/prof-1", []);

  Future<void> openProfessor(WidgetTester tester) => pumpScreen(
    tester,
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              UserInfoBloc(uid: "prof-1", userType: enUserType.professor)
                ..add(LoadUserInfo()),
        ),
        BlocProvider(
          create: (_) => OfficeHoursBloc(uid: "prof-1")..add(LoadOfficeHours()),
        ),
        BlocProvider(
          create: (_) =>
              BlockedDatesBloc(uid: "prof-1")..add(LoadBlockedDates()),
        ),
      ],
      child: const ProfileScreen(),
    ),
    userId: "prof-1",
    userType: enUserType.professor,
  );

  test('Office hours: each operation has its own status', () async {
    final api = professorApi()
      ..on("POST $hours", hour(2, day: 0))
      ..on("PUT /User/prof/prof-1/officeHour/2", hour(2, day: 3))
      ..on("DELETE /User/officeHour/1", "", 500);
    await api.run(() async {
      final bloc = OfficeHoursBloc(uid: "prof-1");
      await dispatch(
        bloc,
        LoadOfficeHours(),
        (s) => s.status == enStatus.success,
      );
      final value = DtoOfficeHour.fromJson(hour(2, day: 0));
      final added = await dispatch(
        bloc,
        AddOfficeHour(officeHour: value),
        (s) => s.addStatus == enStatus.success,
      );
      expect(added.officeHours.map((o) => o.id), [2, 1]);
      expect(added.editStatus, enStatus.initial);
      final edited = await dispatch(
        bloc,
        EditOfficeHour(officeHour: value),
        (s) => s.editStatus == enStatus.success,
      );
      expect(edited.officeHours.map((o) => o.id), [1, 2]);
      final failed = await dispatch(
        bloc,
        DeleteOfficeHour(id: 1),
        (s) => s.deleteStatus == enStatus.failure,
      );
      expect(failed.officeHours.length, 2);
      expect(failed.status, enStatus.success);
      expect(failed.isBusy, isFalse);
    });
  });

  testWidgets('Blocking a date reloads the appointments', (tester) async {
    final api = professorApi()
      ..on("POST $dates", {"id": 4, "date": "2030-01-01"})
      ..on("DELETE /User/blockeddate/4", "", 204);
    await api.run(() async {
      await openProfessor(tester);
      expect(find.text("Dr. Ahmad"), findsOneWidget);
      expect(find.text("Room 5"), findsOneWidget);
      expect(find.text("20 minutes"), findsOneWidget);
      expect(find.text("No blocked dates"), findsOneWidget);

      await tap(tester, find.text("Block a date"));
      await tap(tester, find.text("Block"));
      expect(find.text("Tue, 1 Jan 2030"), findsOneWidget);
      expect(api.count("GET /Appointments/prof/prof-1"), 1);

      await tap(tester, find.byTooltip("Unblock date"));
      await tap(tester, find.text("Unblock"));
      expect(find.text("No blocked dates"), findsOneWidget);
      expect(api.count("GET /Appointments/prof/prof-1"), 1);
    });
  });

  testWidgets('A failed load shows Retry, not an empty list', (tester) async {
    final api = professorApi()..on("GET $hours", "", 500);
    await api.run(() async {
      await openProfessor(tester);
      expect(find.text("No office hours yet"), findsNothing);
      api.on("GET $hours", []);
      await tap(tester, find.text("Retry"));
      expect(find.text("No office hours yet"), findsOneWidget);
    });
  });

  testWidgets('Student sees the info, adds a skill and removes it', (
    tester,
  ) async {
    final api = FakeApi()
      ..on("GET /User/student/student-1", {
        "id": "student-1",
        "name": "Lina",
        "educationLevel": "Bachelor",
        "gpa": 3.5,
      })
      ..on("GET $skills", [
        {"id": 1, "name": "Flutter"},
      ])
      ..on("GET /User/skills/search", [
        {"id": 1, "name": "Flutter"},
        {"id": 2, "name": "C#"},
      ])
      ..on("POST $skills/2", {"id": 2, "name": "C#"})
      ..on("DELETE $skills/2", "", 204);
    await api.run(() async {
      await pumpScreen(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  UserInfoBloc(uid: "student-1", userType: enUserType.student)
                    ..add(LoadUserInfo()),
            ),
            BlocProvider(
              create: (_) => SkillsBloc(uid: "student-1")..add(LoadSkills()),
            ),
          ],
          child: const ProfileScreen(),
        ),
      );
      expect(find.text("Lina"), findsOneWidget);
      expect(find.text("GPA 3.5"), findsOneWidget);

      await tap(tester, find.text("Add skill"));
      // Flutter is not offered again, the student already has it.
      expect(find.widgetWithText(ListTile, "Flutter"), findsNothing);
      await tap(tester, find.widgetWithText(ListTile, "C#"));
      expect(find.text("C#"), findsOneWidget);

      await tap(tester, find.byTooltip("Remove skill").first);
      expect(find.text("C#"), findsNothing);
      expect(find.text("Flutter"), findsOneWidget);
    });
  });

  testWidgets('The booking dialog only asks for the purpose', (tester) async {
    BookingPurpose? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showBookingPurposeDialog(
              context,
              professor: DtoProf(
                name: "Ahmad",
                slotDuration: 20,
                officeLocation: "Room 5",
              ),
              slot: DtoSlots(
                startTime: DateTime(2030, 1, 1, 9),
                endTime: DateTime(2030, 1, 1, 9, 20),
              ),
            ),
            child: const Text("Open"),
          ),
        ),
      ),
    );
    await tap(tester, find.text("Open"));
    expect(find.byType(TextField), findsNothing);
    final confirm = find.widgetWithText(FilledButton, "Confirm booking");
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tap(tester, find.text("Select meeting purpose"));
    await tap(tester, find.text("Exam review").last);
    await tap(tester, confirm);
    expect(result, BookingPurpose.exam);
  });
}
