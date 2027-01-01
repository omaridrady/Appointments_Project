import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('Student creates a team and sees it', (tester) async {
    final api = FakeApi()
      ..on("GET /Project/student/student-1", [projectJson()])
      ..on(
        "POST /Team/project/1/student/student-1",
        teamJson(members: ["student-1"]),
        201,
      );
    await api.run(() async {
      await pumpScreen(tester, const TeamScreen());
      await tap(tester, find.text("Mobile Development"));
      await tap(tester, find.text("Create team"));

      final create = find.widgetWithText(FilledButton, "Create team").last;
      expect(tester.widget<FilledButton>(create).onPressed, isNull);
      await tester.enterText(find.byType(TextField), "Code Builders");
      await tester.pump();
      await tap(tester, create);

      expect(find.text("Team created"), findsOneWidget);
      expect(find.text("Code Builders"), findsOneWidget);
      expect(find.text("Team leader"), findsOneWidget);
      expect(find.text("3 more can join"), findsOneWidget);
      expect(find.text("1 more member needed"), findsOneWidget);
    });
  });
}
