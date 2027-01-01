import 'dart:convert';

import 'package:appointments_projects_app/Project/View/Screens/project_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  FakeApi api({bool hasProject = true, bool hasPhase = false}) {
    final fake = FakeApi()
      ..on("GET /Course/prof/prof-1", [
        {"courseId": 2, "courseName": "Mobile Development"},
      ]);
    if (hasProject) {
      fake.on(
        "GET /Project/course/2",
        courseProjectJson(milestones: [if (hasPhase) milestoneJson(1)]),
      );
    }
    return fake;
  }

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(
      tester,
      const ProjectScreen(),
      userId: "prof-1",
      userType: enUserType.professor,
    );
    await tap(tester, find.text("Mobile Development"));
  }

  testWidgets("Professor creates a project", (tester) async {
    final fake = api(hasProject: false)
      ..on("POST /Project/course/2", courseProjectJson(), 201);
    await fake.run(() async {
      await open(tester);
      expect(find.text("No project yet"), findsOneWidget);
      expect(find.text("Add phase"), findsNothing);
      await tap(tester, find.text("Create project"));
      await tap(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      expect(find.text("Project created"), findsOneWidget);
      expect(find.text("Team size"), findsOneWidget);
    });
  });

  testWidgets("Project settings validate the sizes", (tester) async {
    await api().run(() async {
      await open(tester);
      await tap(tester, find.byTooltip("Edit project settings"));
      await tester.enterText(find.byType(TextFormField).first, "9");
      await tester.pump();
      final save = find.widgetWithText(FilledButton, "Save");
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
    });
  });

  testWidgets("Professor adds a phase", (tester) async {
    final fake = api();
    fake.routes["POST /Project/1/milestone"] = (request) =>
        reply({...milestoneJson(9), ...jsonDecode(request.body)});
    await fake.run(() async {
      await open(tester);
      await tap(tester, find.text("Add phase"));
      await tester.enterText(find.byType(TextFormField).at(0), "Proposal");
      await tester.enterText(find.byType(TextFormField).at(1), "Write it");
      await tap(tester, find.text("Select date and time"));
      await tap(tester, find.byTooltip("Next month"));
      await tap(
        tester,
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.text("15"),
            )
            .first,
      );
      await tap(tester, find.text("OK"));
      await tap(tester, find.text("OK"));
      await tap(tester, find.widgetWithText(FilledButton, "Add phase"));
      expect(find.text("Proposal"), findsOneWidget);
      expect(find.text("Phase added"), findsOneWidget);
    });
  });

  testWidgets("Professor edits a phase", (tester) async {
    final fake = api(hasPhase: true)
      ..on("PUT /Project/milestone/1", milestoneJson(1, name: "Updated"));
    await fake.run(() async {
      await open(tester);
      await tap(tester, find.byTooltip("Phase actions"));
      await tap(tester, find.text("Edit phase"));
      await tap(tester, find.widgetWithText(FilledButton, "Save"));
      expect(find.text("Updated"), findsOneWidget);
    });
  });

  testWidgets("Deleting needs a confirmation, and shows the API's error", (
    tester,
  ) async {
    final fake = api(hasPhase: true)
      ..on("DELETE /Project/milestone/1", "The phase has submissions", 409);
    await fake.run(() async {
      await open(tester);
      await tap(tester, find.byTooltip("Phase actions"));
      await tap(tester, find.text("Delete phase"));
      await tap(tester, find.text("Cancel"));
      expect(fake.count("DELETE /Project/milestone/1"), 0);

      await tap(tester, find.byTooltip("Phase actions"));
      await tap(tester, find.text("Delete phase"));
      await tap(tester, find.widgetWithText(FilledButton, "Delete"));
      expect(find.text("The phase has submissions"), findsOneWidget);
      expect(find.text("Phase 1"), findsOneWidget);
    });
  });
}
