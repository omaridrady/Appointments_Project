import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:appointments_projects_app/Team/View/Widgets/student_card.dart';
import 'package:appointments_projects_app/models/dto_student_search.dart';

final student = DtoStudentSearch.fromJson({
  "id": "student-2",
  "name": "Sara",
  "skills": [
    {"id": 1, "name": "Flutter"},
  ],
});

Future<void> pumpCard(WidgetTester tester, StudentCard card) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: card)),
    ),
  );
}

Finder inviteButton() {
  return find.byWidgetPredicate((widget) => widget is OutlinedButton);
}

void main() {
  testWidgets('Student card has exactly one working Invite button', (
    tester,
  ) async {
    int inviteCalls = 0;

    await pumpCard(
      tester,
      StudentCard(student: student, onInvite: () => inviteCalls++),
    );

    expect(find.text("Invite"), findsOneWidget);
    expect(inviteButton(), findsOneWidget);

    await tester.tap(find.text("Invite"));
    await tester.pumpAndSettle();

    expect(inviteCalls, 1);
  });

  testWidgets('Invitation button is disabled while sending and after success', (
    tester,
  ) async {
    await pumpCard(
      tester,
      StudentCard(
        student: student,
        isInviting: true,
        invitationBusy: true,
        onInvite: () {},
      ),
    );

    expect(find.text("Sending..."), findsOneWidget);
    expect(inviteButton(), findsOneWidget);

    expect(tester.widget<OutlinedButton>(inviteButton()).onPressed, isNull);

    await pumpCard(
      tester,
      StudentCard(student: student, invitationSent: true, onInvite: () {}),
    );

    expect(find.text("Invitation sent"), findsOneWidget);
    expect(inviteButton(), findsOneWidget);

    expect(tester.widget<OutlinedButton>(inviteButton()).onPressed, isNull);
  });
}
