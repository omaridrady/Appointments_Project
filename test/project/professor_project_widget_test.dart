import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/models/user_type.dart';
import 'package:appointments_projects_app/Project/View/Screens/project_screen.dart';
import 'package:appointments_projects_app/Project/View/Screens/professor_project_screen.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_milestone_card.dart';

import 'professor_project_test.dart' show FakeProjectApi, milestoneJson;

Future<void> withProjectScreen(
  WidgetTester tester,
  FakeProjectApi api,
  Future<void> Function() body,
) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await http.runWithClient(() async {
    try {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProjectScreen(userId: "prof-1", userType: enUserType.professor),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text("Graduation Project"));
      await tester.pumpAndSettle();

      await body();
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  }, () => MockClient(api.handle));
}

void addSamplePhase(FakeProjectApi api) {
  api.milestones.add(
    milestoneJson(
      100,
      "Proposal",
      DateTime.now().add(const Duration(days: 10)),
    ),
  );
}

Future<void> openPhaseAction(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip("Phase actions"));
  await tester.pumpAndSettle();

  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("Professor opens project screen and views project phases", (
    tester,
  ) async {
    final api = FakeProjectApi();
    addSamplePhase(api);

    await withProjectScreen(tester, api, () async {
      expect(find.byType(ProfessorProjectScreen), findsOneWidget);

      expect(find.text("Project phases"), findsOneWidget);
      expect(find.text("Proposal"), findsOneWidget);
      expect(find.byType(ProjectMilestoneCard), findsOneWidget);
    });
  });

  testWidgets("Professor creates a project for a course without one", (
    tester,
  ) async {
    final api = FakeProjectApi()..hasProject = false;

    await withProjectScreen(tester, api, () async {
      expect(find.text("No project yet"), findsOneWidget);

      await tester.tap(find.text("Create project"));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, "Create"));

      await tester.pumpAndSettle();

      expect(api.hasProject, isTrue);
      expect(api.writes.single.method, "POST");
      expect(find.text("Team size"), findsOneWidget);
      expect(find.text("No project yet"), findsNothing);
    });
  });

  testWidgets("Project settings validate minimum and maximum size", (
    tester,
  ) async {
    final api = FakeProjectApi();

    await withProjectScreen(tester, api, () async {
      await tester.tap(find.byTooltip("Edit project settings"));
      await tester.pumpAndSettle();

      final inputs = find.byType(TextFormField);
      final saveButton = find.widgetWithText(FilledButton, "Save");

      await tester.enterText(inputs.at(0), "5");
      await tester.enterText(inputs.at(1), "2");
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);

      await tester.enterText(inputs.at(0), "3");
      await tester.enterText(inputs.at(1), "5");
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(api.minSize, 3);
      expect(api.maxSize, 5);
      expect(api.writes.single.method, "PUT");
    });
  });

  testWidgets("Professor adds a phase using date and time pickers", (
    tester,
  ) async {
    final api = FakeProjectApi();

    await withProjectScreen(tester, api, () async {
      await tester.tap(find.text("Add phase"));
      await tester.pumpAndSettle();

      final addButton = find.widgetWithText(FilledButton, "Add phase");

      expect(tester.widget<FilledButton>(addButton).onPressed, isNull);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        "Project proposal",
      );

      await tester.enterText(
        find.byType(TextFormField).at(1),
        "Submit the initial proposal",
      );

      await tester.tap(find.text("Select date and time"));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip("Next month"));
      await tester.pumpAndSettle();

      await tester.tap(
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.text("15"),
            )
            .first,
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text("OK"));
      await tester.pumpAndSettle();

      expect(find.byType(TimePickerDialog), findsOneWidget);

      await tester.tap(find.text("OK"));
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(addButton).onPressed, isNotNull);

      await tester.tap(addButton);
      await tester.pumpAndSettle();

      expect(api.writes.single.method, "POST");
      expect(api.milestones.length, 1);
      expect(find.text("Project proposal"), findsOneWidget);
    });
  });

  testWidgets("Professor edits an existing phase", (tester) async {
    final api = FakeProjectApi();
    addSamplePhase(api);

    await withProjectScreen(tester, api, () async {
      await openPhaseAction(tester, "Edit phase");

      await tester.enterText(
        find.byType(TextFormField).at(0),
        "Updated proposal",
      );

      await tester.tap(find.widgetWithText(FilledButton, "Save"));

      await tester.pumpAndSettle();

      expect(api.writes.single.method, "PUT");
      expect(find.text("Updated proposal"), findsOneWidget);
      expect(find.text("Proposal"), findsNothing);
    });
  });

  testWidgets("Deleting a phase requires confirmation", (tester) async {
    final api = FakeProjectApi();
    addSamplePhase(api);

    await withProjectScreen(tester, api, () async {
      await openPhaseAction(tester, "Delete phase");

      await tester.tap(find.text("Cancel"));
      await tester.pumpAndSettle();

      expect(api.writes, isEmpty);
      expect(find.text("Proposal"), findsOneWidget);

      await openPhaseAction(tester, "Delete phase");

      await tester.tap(find.widgetWithText(FilledButton, "Delete"));

      await tester.pumpAndSettle();

      expect(api.writes.single.method, "DELETE");
      expect(find.text("Proposal"), findsNothing);
      expect(find.text("No phases added yet"), findsOneWidget);
    });
  });

  testWidgets("Phase remains visible if backend rejects deletion", (
    tester,
  ) async {
    final api = FakeProjectApi()..rejectDelete = true;
    addSamplePhase(api);

    await withProjectScreen(tester, api, () async {
      await openPhaseAction(tester, "Delete phase");

      await tester.tap(find.widgetWithText(FilledButton, "Delete"));

      await tester.pumpAndSettle();

      expect(
        find.text("The milestone already has submissions"),
        findsOneWidget,
      );

      expect(find.text("Proposal"), findsOneWidget);
      expect(api.milestones.length, 1);
    });
  });
}
