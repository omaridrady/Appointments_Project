import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appointments_projects_app/Team/View/Widgets/student_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/my_team_card.dart';
import 'package:appointments_projects_app/models/dto_student_search.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_member.dart';

DtoTeam createTeam({int maxSize = 4}) {
  return DtoTeam(
    id: 1,
    name: "Code Builders",
    projectId: 1,
    courseName: "Mobile Development",
    profName: "Dr. Ahmad",
    leaderId: "student-1",
    minStudentNumber: 1,
    maxStudentNumber: maxSize,
    members: const [DtoTeamMember(studentId: "student-1", name: "Lina")],
  );
}

Future<void> pumpCard(WidgetTester tester, Widget card) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: card)),
    ),
  );
}

void main() {
  testWidgets('Student card displays name, message and skills', (tester) async {
    final student = DtoStudentSearch.fromJson({
      "id": "student-2",
      "name": "Sara",
      "skills": [
        {"id": 1, "name": "Flutter"},
        {"id": 2, "name": "Dart"},
      ],
    });

    await pumpCard(
      tester,
      StudentCard(student: student, message: "Looking for a team"),
    );

    expect(find.text("Sara"), findsOneWidget);
    expect(find.text("Looking for a team"), findsOneWidget);
    expect(find.text("Flutter"), findsOneWidget);
    expect(find.text("Dart"), findsOneWidget);
  });

  testWidgets('Only a leader with available space can find members', (
    tester,
  ) async {
    bool searchOpened = false;

    // Leader with available space.

    await pumpCard(
      tester,
      MyTeamCard(
        team: createTeam(),
        userId: "student-1",
        onFindMember: () => searchOpened = true,
      ),
    );

    final button = find.text("Find a new member");

    expect(button, findsOneWidget);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(searchOpened, isTrue);

    // Non-leader.

    await pumpCard(
      tester,
      MyTeamCard(team: createTeam(), userId: "student-2", onFindMember: () {}),
    );

    expect(button, findsNothing);

    // Full team.

    await pumpCard(
      tester,
      MyTeamCard(
        team: createTeam(maxSize: 1),
        userId: "student-1",
        onFindMember: () {},
      ),
    );

    expect(button, findsNothing);
  });
}
