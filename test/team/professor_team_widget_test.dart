import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

Map<String, dynamic> profTeam(int id, {bool late = false, bool size = false}) =>
    {
      "id": id,
      "name": "Team $id",
      "members": [
        {"studentId": "student-$id", "name": "Name $id"},
      ],
      "lastSubmission": null,
      "hasLateMilestone": late,
      "hasSizeProblem": size,
    };

void main() {
  const random = "POST /Team/course/2/prof/prof-1/random/3";

  FakeApi api({bool hasProject = true}) {
    final fake = FakeApi()
      ..on("GET /Course/prof/prof-1", [
        {"courseId": 2, "courseName": "Mobile Development"},
      ])
      ..on("GET /Team/course/2/prof/prof-1", [
        profTeam(1, late: true, size: true),
      ])
      ..on("GET /Submission/team/1", [teamMilestoneJson(1)]);
    if (hasProject) fake.on("GET /Project/course/2", courseProjectJson());
    return fake;
  }

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(
      tester,
      const TeamScreen(),
      userId: "prof-1",
      userType: enUserType.professor,
    );
    await tap(tester, find.text("Mobile Development"));
  }

  testWidgets("Team card shows its problems and opens the project", (
    tester,
  ) async {
    await api().run(() async {
      await open(tester);
      expect(find.text("Late phase"), findsOneWidget);
      expect(find.text("1 more member needed"), findsOneWidget);
      await tap(tester, find.text("View project"));
      expect(find.text("Phase 1"), findsOneWidget);
    });
  });

  testWidgets("No assignment without a project", (tester) async {
    await api(hasProject: false).run(() async {
      await open(tester);
      expect(find.text("No project yet"), findsOneWidget);
      expect(find.text("Assign remaining students"), findsNothing);
    });
  });

  testWidgets("Assignment validates the size and updates the teams", (
    tester,
  ) async {
    final fake = api()..on(random, [profTeam(1), profTeam(2)]);
    await fake.run(() async {
      await open(tester);
      await tap(tester, find.text("Assign remaining students"));
      final assign = find.widgetWithText(FilledButton, "Assign");
      await tester.enterText(find.byType(TextFormField), "9");
      await tester.pump();
      expect(tester.widget<FilledButton>(assign).onPressed, isNull);
      await tester.enterText(find.byType(TextFormField), "3");
      await tester.pump();
      await tap(tester, assign);
      expect(find.text("Team 2"), findsOneWidget);
      expect(find.text("2 teams"), findsOneWidget);
    });
  });

  testWidgets("Cancel changes nothing, and a failure keeps the teams", (
    tester,
  ) async {
    final fake = api()
      ..on("POST /Team/course/2/prof/prof-1/random/2", "No students", 409);
    await fake.run(() async {
      await open(tester);
      await tap(tester, find.text("Assign remaining students"));
      await tap(tester, find.text("Cancel"));
      expect(fake.calls.where((c) => c.startsWith("POST")), isEmpty);
      await tap(tester, find.text("Assign remaining students"));
      await tap(tester, find.widgetWithText(FilledButton, "Assign"));
      expect(find.text("No students"), findsOneWidget);
      expect(find.text("Team 1"), findsOneWidget);
    });
  });
}
