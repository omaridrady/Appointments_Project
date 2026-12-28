import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/models/user_type.dart';
import 'package:appointments_projects_app/Project/View/Screens/project_screen.dart';
import 'package:appointments_projects_app/Project/View/Screens/student_project_screen.dart';
import 'package:appointments_projects_app/Project/View/Screens/professor_team_project_screen.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_team_card.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';

import 'student_project_test.dart' show FakeStudentProjectApi;
import '../team/professor_team_test.dart' show FakeProfessorApi;

Future<void> withScreen(
  WidgetTester tester,
  Widget screen,
  Future<http.Response> Function(http.Request) handler,
  Future<void> Function() body,
) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await http.runWithClient(() async {
    try {
      await tester.pumpWidget(MaterialApp(home: screen));

      await tester.pumpAndSettle();

      await body();
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  }, () => MockClient(handler));
}

const studentScreen = ProjectScreen(
  userId: "student-1",
  userType: enUserType.student,
);

Future<void> chooseCourse(WidgetTester tester) async {
  await tester.tap(find.text("Graduation Project"));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    "Student views their team and project phases without edit actions",
    (tester) async {
      final api = FakeStudentProjectApi();

      await withScreen(tester, studentScreen, api.handle, () async {
        expect(find.byType(StudentProjectScreen), findsOneWidget);

        await chooseCourse(tester);

        expect(find.text("Team Alpha"), findsOneWidget);
        expect(find.text("Project proposal"), findsOneWidget);
        expect(find.text("Project phases"), findsOneWidget);

        expect(find.text("Add phase"), findsNothing);
        expect(find.byTooltip("Phase actions"), findsNothing);
        expect(find.byTooltip("Edit project settings"), findsNothing);
      });
    },
  );

  testWidgets("Student without team sees team membership requirement", (
    tester,
  ) async {
    final api = FakeStudentProjectApi()..hasTeam = false;

    await withScreen(tester, studentScreen, api.handle, () async {
      await chooseCourse(tester);

      expect(
        find.text(
          "Join or create a team in the Team tab "
          "to view your team project.",
        ),
        findsOneWidget,
      );

      expect(find.text("Project proposal"), findsNothing);
      expect(api.projectReads, 0);
    });
  });

  testWidgets("Student can refresh courses after membership failure", (
    tester,
  ) async {
    final api = FakeStudentProjectApi()..isMember = false;

    await withScreen(tester, studentScreen, api.handle, () async {
      await chooseCourse(tester);

      expect(find.text("Refresh courses"), findsOneWidget);
      expect(find.text("Project proposal"), findsNothing);

      api.isMember = true;

      await tester.tap(find.text("Refresh courses"));
      await tester.pumpAndSettle();

      await chooseCourse(tester);

      expect(find.text("Project proposal"), findsOneWidget);
    });
  });

  testWidgets("Professor opens team project phases from Teams screen", (
    tester,
  ) async {
    final api = FakeProfessorApi();

    await withScreen(
      tester,
      const TeamScreen(userId: "prof-1", userType: enUserType.professor),
      api.handle,
      () async {
        await chooseCourse(tester);

        final card = find.byType(ProfessorTeamCard).first;

        final button = find.descendant(
          of: card,
          matching: find.text("View project phases"),
        );

        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(find.byType(ProfessorTeamProjectScreen), findsOneWidget);

        expect(find.text("Alpha"), findsOneWidget);
        expect(find.text("Proposal"), findsOneWidget);
        expect(find.byTooltip("Phase actions"), findsNothing);
      },
    );
  });

  test("Team and project services preserve Arabic text", () async {
    await http.runWithClient(
      () async {
        final team = await TeamService.getTeam(20);

        final project = await ProjectService.getProjectForCourse(1);

        expect(team.name, "فريق الإبداع");

        expect(project!.milestones.single.name, "تحليل المتطلبات");

        expect(
          project.milestones.single.description,
          "تسليم المتطلبات الوظيفية",
        );
      },
      () => MockClient((request) async {
        final path = request.url.path;

        Map<String, dynamic> data;

        if (path.endsWith("/Team/20")) {
          data = {
            "id": 20,
            "name": "فريق الإبداع",
            "projectId": 10,
            "courseName": "Graduation Project",
            "profName": "Dr. Ahmad",
            "leaderId": "student-1",
            "minStudentNumber": 2,
            "maxStudentNumber": 4,
            "members": [
              {"studentId": "student-1", "name": "لينا"},
            ],
          };
        } else if (path.endsWith("/Project/course/1")) {
          data = {
            "id": 10,
            "courseId": 1,
            "courseName": "Graduation Project",
            "minStudentNumber": 2,
            "maxStudentNumber": 4,
            "milestones": [
              {
                "id": 100,
                "name": "تحليل المتطلبات",
                "description": "تسليم المتطلبات الوظيفية",
                "createdAt": "2026-12-01T10:00:00",
                "deadLine": "2027-01-20T23:59:00",
              },
            ],
          };
        } else {
          throw StateError("Unexpected request: $path");
        }

        return http.Response.bytes(
          utf8.encode(jsonEncode(data)),
          200,
          headers: {"content-type": "application/json; charset=utf-8"},
        );
      }),
    );
  });
}
