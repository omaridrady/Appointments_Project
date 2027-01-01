import 'package:appointments_projects_app/Team/View/Screens/member_search_screen.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('Both tabs work, and Invite is disabled after sending', (
    tester,
  ) async {
    final api = FakeApi()
      ..on("GET /TeamInvitation/request/course/2/prof/prof-1", [
        requestJson(id: 6, studentId: "student-2", name: "Sara"),
      ])
      ..on("GET /TeamInvitation/search/course/2/prof/prof-1", [
        studentJson("student-2", "Sara"),
      ])
      ..on(
        "POST /TeamInvitation/team/10/leader/student-1/student/student-2",
        invitationJson(1),
      );
    await api.run(() async {
      await pumpScreen(
        tester,
        MemberSearchScreen(
          courseId: 2,
          profId: "prof-1",
          team: DtoTeam.fromJson(teamJson(members: ["student-1"])),
        ),
      );
      expect(find.text("Sara"), findsOneWidget);
      expect(find.text("Looking for a team"), findsOneWidget);
      expect(find.text("Flutter"), findsOneWidget);

      await tap(tester, find.text("Invite"));
      // On the button and in the snack bar.
      expect(find.text("Invitation sent"), findsNWidgets(2));
      expect(find.text("Invite"), findsNothing);

      await tap(tester, find.text("Search students"));
      await tester.enterText(find.byType(TextField), "Sa");
      await settle(tester);
      expect(find.text("Sara"), findsOneWidget);
      expect(find.text("Invite"), findsNothing);
    });
  });
}
