import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appointments_projects_app/Team/View/Widgets/invitation_card.dart';
import 'package:appointments_projects_app/models/dto_team_invitation.dart';

final invitation = DtoTeamInvitation.fromJson({
  "id": 1,
  "teamId": 1,
  "courseId": 1,
  "teamName": "Code Builders",
  "courseName": "Graduation Project",
  "leaderName": "Lina",
  "status": "pending",
  "createdAt": "2026-12-28T10:00:00.000",
});

Future<void> pumpCard(WidgetTester tester, InvitationCard card) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: card)),
    ),
  );
}

void main() {
  testWidgets('Invitation card displays information and action buttons', (
    tester,
  ) async {
    int acceptCalls = 0;
    int declineCalls = 0;

    await pumpCard(
      tester,
      InvitationCard(
        invitation: invitation,
        onAccept: () => acceptCalls++,
        onDecline: () => declineCalls++,
      ),
    );

    expect(find.text("Code Builders"), findsOneWidget);
    expect(find.text("Graduation Project"), findsOneWidget);
    expect(find.text("Invited by Lina"), findsOneWidget);
    expect(find.text("Accept"), findsOneWidget);
    expect(find.text("Decline"), findsOneWidget);

    await tester.tap(find.text("Accept"));
    await tester.pump();

    await tester.tap(find.text("Decline"));
    await tester.pump();

    expect(acceptCalls, 1);
    expect(declineCalls, 1);
  });

  testWidgets('Invitation actions are disabled while processing', (
    tester,
  ) async {
    await pumpCard(
      tester,
      InvitationCard(
        invitation: invitation,
        isProcessing: true,
        onAccept: () {},
        onDecline: () {},
      ),
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, "Accept"))
          .onPressed,
      isNull,
    );

    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, "Decline"),
          )
          .onPressed,
      isNull,
    );
  });
}
