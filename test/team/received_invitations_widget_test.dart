import 'dart:async';

import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('Accepting returns to the team screen and opens the team', (
    tester,
  ) async {
    final answer = Completer<void>();
    final api = FakeApi()
      ..on("GET /Project/student/student-1", [projectJson()])
      ..on("GET /TeamInvitation/student/student-1", [invitationJson(1)])
      ..on("GET /Team/10", teamJson());
    api.routes["PATCH /TeamInvitation/1/student/student-1/accept"] = (_) async {
      await answer.future;
      return reply(teamJson());
    };
    await api.run(() async {
      await pumpScreen(tester, const TeamScreen());
      await tap(tester, find.text("Invitations"));
      expect(find.text("Team 1"), findsOneWidget);
      expect(find.text("Invited by Sara"), findsOneWidget);

      await tap(tester, find.text("Accept"));
      // Both buttons are disabled while it is running.
      final accept = find.widgetWithText(FilledButton, "Accept");
      final decline = find.widgetWithText(OutlinedButton, "Decline");
      expect(tester.widget<FilledButton>(accept).onPressed, isNull);
      expect(tester.widget<OutlinedButton>(decline).onPressed, isNull);

      api.on("GET /Project/student/student-1", [projectJson(teamId: 10)]);
      answer.complete();
      await settle(tester);
      expect(find.text("Team invitations"), findsNothing);
      expect(find.text("You joined the team"), findsOneWidget);
      expect(find.text("Code Builders"), findsOneWidget);
    });
  });

  testWidgets('Declining stays on the page', (tester) async {
    final api = FakeApi()
      ..on("GET /Project/student/student-1", [projectJson()])
      ..on("GET /TeamInvitation/student/student-1", [invitationJson(1)])
      ..on("PATCH /TeamInvitation/1/student/student-1/decline", "", 204);
    await api.run(() async {
      await pumpScreen(tester, const TeamScreen());
      await tap(tester, find.text("Invitations"));
      await tap(tester, find.text("Decline"));
      expect(find.text("Invitation declined"), findsOneWidget);
      expect(find.text("No pending invitations"), findsOneWidget);
    });
  });
}
