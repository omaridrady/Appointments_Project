import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/models/user_type.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:appointments_projects_app/Team/View/Screens/professor_team_screen.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_team_card.dart';

import 'professor_team_test.dart' show FakeProfessorApi;

Future<void> withProfessorScreen(
  WidgetTester tester,
  FakeProfessorApi api,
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
          home: TeamScreen(userId: "prof-1", userType: enUserType.professor),
        ),
      );

      await tester.pumpAndSettle();

      await body();
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  }, () => MockClient(api.handle));
}

Future<void> chooseCourse(WidgetTester tester) async {
  await tester.tap(find.text("Graduation Project"));
  await tester.pumpAndSettle();
}

Future<void> openAssignmentDialog(WidgetTester tester) async {
  await tester.tap(find.text("Assign remaining students"));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    "Professor opens the correct screen and sees problematic teams first",
    (tester) async {
      final api = FakeProfessorApi();

      await withProfessorScreen(tester, api, () async {
        expect(find.byType(ProfessorTeamScreen), findsOneWidget);

        expect(find.text("Graduation Project"), findsOneWidget);

        expect(find.text("Create a team"), findsNothing);

        await chooseCourse(tester);

        final cards = tester.widgetList<ProfessorTeamCard>(
          find.byType(ProfessorTeamCard),
        );

        expect(cards.map((card) => card.team.name).toList(), ["Alpha", "Zeta"]);

        expect(find.text("Size problem"), findsOneWidget);
      });
    },
  );

  testWidgets("Course without project does not offer random assignment", (
    tester,
  ) async {
    final api = FakeProfessorApi()..noProject = true;

    await withProfessorScreen(tester, api, () async {
      await chooseCourse(tester);

      expect(
        find.text("No project has been defined for this course."),
        findsOneWidget,
      );

      expect(find.text("Assign remaining students"), findsNothing);
    });
  });

  testWidgets("Assignment dialog validates size and updates teams", (
    tester,
  ) async {
    final api = FakeProfessorApi();

    await withProfessorScreen(tester, api, () async {
      await chooseCourse(tester);
      await openAssignmentDialog(tester);

      final field = find.byType(TextFormField);
      final assignButton = find.widgetWithText(FilledButton, "Assign");

      await tester.enterText(field, "5");
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(assignButton).onPressed, isNull);

      await tester.enterText(field, "3");
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(assignButton).onPressed, isNotNull);

      await tester.tap(assignButton);
      await tester.pumpAndSettle();

      expect(api.assignmentCalls, 1);
      expect(find.text("Beta"), findsOneWidget);
      expect(find.byType(ProfessorTeamCard), findsNWidgets(3));
    });
  });

  testWidgets("Cancelling assignment does not change teams", (tester) async {
    final api = FakeProfessorApi();

    await withProfessorScreen(tester, api, () async {
      await chooseCourse(tester);
      await openAssignmentDialog(tester);

      await tester.tap(find.text("Cancel"));
      await tester.pumpAndSettle();

      expect(api.assignmentCalls, 0);
      expect(find.byType(ProfessorTeamCard), findsNWidgets(2));
    });
  });

  testWidgets("Failed assignment keeps the previous team list", (tester) async {
    final api = FakeProfessorApi()..failAssignment = true;

    await withProfessorScreen(tester, api, () async {
      await chooseCourse(tester);
      await openAssignmentDialog(tester);

      await tester.enterText(find.byType(TextFormField), "3");
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, "Assign"));

      await tester.pumpAndSettle();

      expect(api.assignmentCalls, 1);
      expect(find.text("Assignment failed"), findsOneWidget);
      expect(find.byType(ProfessorTeamCard), findsNWidgets(2));
    });
  });

  testWidgets("Team card displays both late milestone and size warnings", (
    tester,
  ) async {
    final team = DtoProfTeam.fromJson({
      "id": 1,
      "name": "Team Alpha",
      "members": [
        {"studentId": "student-1", "name": "Lina Haddad"},
      ],
      "lastSubmission": null,
      "hasLateMilestone": true,
      "hasSizeProblem": true,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfessorTeamCard(team: team)),
      ),
    );

    expect(find.text("Late milestone"), findsOneWidget);
    expect(find.text("Size problem"), findsOneWidget);
    expect(find.text("Lina Haddad"), findsOneWidget);
    expect(find.text("No submissions yet"), findsOneWidget);
  });
}
