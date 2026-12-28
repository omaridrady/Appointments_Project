import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/View/Widgets/build_team_card.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';

DtoStudentProject createProject({int? teamId}) {
  return DtoStudentProject.fromJson({
    "projectId": 1,
    "courseId": 1,
    "courseName": "Mobile Development",
    "profName": "Dr. Ahmad",
    "minStudentNumber": 2,
    "maxStudentNumber": 4,
    "teamId": teamId,
  });
}

DtoTeamRequest createRequest() {
  return DtoTeamRequest.fromJson({
    "id": 1,
    "message": "Looking for a team",
    "createdAt": "2026-12-28T10:00:00",
    "student": {
      "id": "student-1",
      "name": "Lina",
      "skills": [
        {"id": 1, "name": "Flutter"},
        {"id": 2, "name": "Dart"},
      ],
    },
  });
}

Future<void> pumpCard(WidgetTester tester, BuildTeamCard card) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: card)),
    ),
  );
}

ListTile postSkillsTile(WidgetTester tester) {
  return tester.widget<ListTile>(
    find.ancestor(
      of: find.text("Post your skills"),
      matching: find.byType(ListTile),
    ),
  );
}

void main() {
  testWidgets('Cannot post without selecting a course', (tester) async {
    await pumpCard(
      tester,
      BuildTeamCard(requestStatus: enStatus.success, onPostSkills: (_) {}),
    );

    expect(postSkillsTile(tester).enabled, isFalse);
  });

  testWidgets('Student with a team cannot post a request', (tester) async {
    await pumpCard(
      tester,
      BuildTeamCard(
        selectedProject: createProject(teamId: 10),
        requestStatus: enStatus.success,
        onPostSkills: (_) {},
      ),
    );

    expect(postSkillsTile(tester).enabled, isFalse);
  });

  testWidgets('Post dialog validates and returns the message', (tester) async {
    String? postedMessage;

    await pumpCard(
      tester,
      BuildTeamCard(
        selectedProject: createProject(),
        requestStatus: enStatus.success,
        onPostSkills: (message) => postedMessage = message,
      ),
    );

    expect(postSkillsTile(tester).enabled, isTrue);

    await tester.tap(find.text("Post your skills"));
    await tester.pumpAndSettle();

    final postButton = find.widgetWithText(FilledButton, "Post");

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.widget<FilledButton>(postButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField), "   ");
    await tester.pump();

    expect(tester.widget<FilledButton>(postButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField), "  Looking for a team  ");
    await tester.pump();

    expect(tester.widget<FilledButton>(postButton).onPressed, isNotNull);

    await tester.tap(postButton);
    await tester.pumpAndSettle();

    expect(postedMessage, "Looking for a team");
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Posted request displays skills and supports deletion', (
    tester,
  ) async {
    bool deleteCalled = false;

    await pumpCard(
      tester,
      BuildTeamCard(
        selectedProject: createProject(),
        teamRequest: createRequest(),
        requestStatus: enStatus.success,
        onPostSkills: (_) {},
        onDeleteRequest: () => deleteCalled = true,
      ),
    );

    expect(find.text("Your posted request"), findsOneWidget);
    expect(find.text("Looking for a team"), findsOneWidget);
    expect(find.text("Flutter"), findsOneWidget);
    expect(find.text("Dart"), findsOneWidget);

    expect(postSkillsTile(tester).enabled, isFalse);

    await tester.ensureVisible(find.text("Delete request"));
    await tester.tap(find.text("Delete request"));
    await tester.pumpAndSettle();

    expect(deleteCalled, isTrue);
  });
}
