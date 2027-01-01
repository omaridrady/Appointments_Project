import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  FakeApi api({bool posted = false}) {
    final fake = FakeApi()
      ..on("GET /Project/student/student-1", [projectJson()])
      ..on(
        "POST /TeamInvitation/request/course/2/student/student-1",
        requestJson(),
        201,
      )
      ..on("DELETE /TeamInvitation/request/5/student/student-1", "", 204);
    if (posted)
      fake.on(
        "GET /TeamInvitation/request/course/2/student/student-1",
        requestJson(),
      );
    return fake;
  }

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(tester, const TeamScreen());
    await tap(tester, find.text("Mobile Development"));
  }

  testWidgets('Nothing to post before choosing a course', (tester) async {
    await api().run(() async {
      await pumpScreen(tester, const TeamScreen());
      expect(find.text("Post team request"), findsNothing);
    });
  });

  testWidgets('Posts a request with a message', (tester) async {
    await api().run(() async {
      await open(tester);
      await tap(tester, find.text("Post team request"));
      final post = find.widgetWithText(FilledButton, "Post request");
      expect(tester.widget<FilledButton>(post).onPressed, isNull);
      await tester.enterText(find.byType(TextField), "Looking for a team");
      await tester.pump();
      await tap(tester, post);
      expect(find.text("Looking for a team"), findsOneWidget);
      expect(find.text("Post team request"), findsNothing);
    });
  });

  testWidgets('A posted request shows the skills and can be deleted', (
    tester,
  ) async {
    await api(posted: true).run(() async {
      await open(tester);
      expect(find.text("Flutter"), findsOneWidget);
      await tap(tester, find.text("Delete request"));
      expect(find.text("Request deleted"), findsOneWidget);
      expect(find.text("Post team request"), findsOneWidget);
    });
  });

  testWidgets('No courses and a failure are different', (tester) async {
    final fake = FakeApi();
    await fake.run(() async {
      await pumpScreen(tester, const TeamScreen());
      fake.on("GET /Project/student/student-1", []);
      await tap(tester, find.text("Retry"));
      expect(find.text("No courses found"), findsOneWidget);
    });
  });
}
