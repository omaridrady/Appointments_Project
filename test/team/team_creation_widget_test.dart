import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/View/Widgets/build_team_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/my_team_card.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_member.dart';

void main() {
  testWidgets('Create team dialog validates the team name', (tester) async {
    String? createdName;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BuildTeamCard(
              selectedProject: DtoStudentProject(
                projectId: 1,
                courseId: 1,
                courseName: "Mobile Development",
                profName: "Dr. Ahmad",
                minStudentNumber: 2,
                maxStudentNumber: 4,
                teamId: null,
              ),
              requestStatus: enStatus.success,
              onCreateTeam: (name) => createdName = name,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text("Create a team"));
    await tester.pumpAndSettle();

    final createButton = find.widgetWithText(FilledButton, "Create");

    expect(find.byType(AlertDialog), findsOneWidget);

    expect(tester.widget<FilledButton>(createButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField), "   ");
    await tester.pump();

    expect(tester.widget<FilledButton>(createButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField), " Code Builders ");
    await tester.pump();

    expect(tester.widget<FilledButton>(createButton).onPressed, isNotNull);

    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(createdName, "Code Builders");
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('My team card displays leader and team size', (tester) async {
    const team = DtoTeam(
      id: 10,
      name: "Code Builders",
      projectId: 1,
      courseName: "Mobile Development",
      profName: "Dr. Ahmad",
      leaderId: "student-1",
      minStudentNumber: 2,
      maxStudentNumber: 4,
      members: [DtoTeamMember(studentId: "student-1", name: "Lina")],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MyTeamCard(team: team, userId: "student-1"),
          ),
        ),
      ),
    );

    expect(find.text("Code Builders"), findsOneWidget);
    expect(find.text("Lina (You)"), findsOneWidget);
    expect(find.text("Leader"), findsOneWidget);
    expect(find.text("1 / 4"), findsOneWidget);

    expect(find.text("The team requires 2–4 members."), findsOneWidget);
  });
}
