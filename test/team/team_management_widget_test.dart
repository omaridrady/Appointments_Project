import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appointments_projects_app/Team/View/Widgets/my_team_card.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_member.dart';

const team = DtoTeam(
  id: 10,
  name: "Code Builders",
  projectId: 1,
  courseName: "Graduation Project",
  profName: "Dr. Ahmad",
  leaderId: "student-1",
  minStudentNumber: 2,
  maxStudentNumber: 4,
  members: [
    DtoTeamMember(studentId: "student-1", name: "Lina"),
    DtoTeamMember(studentId: "student-2", name: "Sara"),
  ],
);

Future<void> pumpCard(WidgetTester tester, MyTeamCard card) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: card)),
    ),
  );
}

void main() {
  testWidgets('Leader manages members with confirmation', (tester) async {
    String? removedMember;
    String? newLeader;

    await pumpCard(
      tester,
      MyTeamCard(
        team: team,
        userId: "student-1",
        onFindMember: () {},
        onLeaveTeam: () {},
        onRemoveMember: (member) {
          removedMember = member.studentId;
        },
        onChangeLeader: (member) {
          newLeader = member.studentId;
        },
      ),
    );

    expect(find.byTooltip("Manage member"), findsOneWidget);

    expect(
      find.text("Transfer leadership before leaving the team."),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byTooltip("Manage member"));

    await tester.tap(find.byTooltip("Manage member"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Remove member"));
    await tester.pumpAndSettle();

    expect(find.text("Remove member?"), findsOneWidget);

    await tester.tap(find.text("Cancel"));
    await tester.pumpAndSettle();

    expect(removedMember, isNull);

    await tester.tap(find.byTooltip("Manage member"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Remove member"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Remove"));
    await tester.pumpAndSettle();

    expect(removedMember, "student-2");

    await tester.tap(find.byTooltip("Manage member"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Make team leader"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Transfer"));
    await tester.pumpAndSettle();

    expect(newLeader, "student-2");
  });

  testWidgets('Regular member can leave but cannot manage others', (
    tester,
  ) async {
    bool leaveCalled = false;

    await pumpCard(
      tester,
      MyTeamCard(
        team: team,
        userId: "student-2",
        onLeaveTeam: () => leaveCalled = true,
        onRemoveMember: (_) {},
        onChangeLeader: (_) {},
      ),
    );

    expect(find.byTooltip("Manage member"), findsNothing);
    expect(find.text("Find a new member"), findsNothing);
    expect(find.text("Leave team"), findsOneWidget);

    await tester.ensureVisible(find.text("Leave team"));
    await tester.tap(find.text("Leave team"));
    await tester.pumpAndSettle();

    expect(find.text("Leave team?"), findsOneWidget);

    await tester.tap(find.text("Leave"));
    await tester.pumpAndSettle();

    expect(leaveCalled, isTrue);
  });
}
