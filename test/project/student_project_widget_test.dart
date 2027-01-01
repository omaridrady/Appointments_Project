import 'package:appointments_projects_app/Project/View/Screens/project_screen.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  FakeApi api({int? teamId = 10, String leaderId = "student-1"}) => FakeApi()
    ..on("GET /Project/student/student-1", [projectJson(teamId: teamId)])
    ..on("GET /Team/10", teamJson(leaderId: leaderId))
    ..on("GET /Submission/team/10", [
      teamMilestoneJson(1, status: "done", submission: submissionJson()),
      teamMilestoneJson(2),
      teamMilestoneJson(3, days: -2, status: "late"),
    ]);

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(tester, const ProjectScreen());
    await tap(tester, find.text("Mobile Development"));
  }

  testWidgets("The leader can only submit an open phase, once", (tester) async {
    await api().run(() async {
      await open(tester);
      expect(find.text("Code Builders"), findsOneWidget);
      expect(find.text("Phase 1"), findsOneWidget);
      expect(find.text("Phase 3"), findsOneWidget);
      // Not phase 1 (already submitted) and not phase 3 (late).
      expect(find.text("Submit phase"), findsOneWidget);
      expect(find.text("Add comment"), findsNothing);
    });
  });

  testWidgets("A member who is not the leader can't submit", (tester) async {
    await api(leaderId: "student-2").run(() async {
      await open(tester);
      expect(find.text("Phase 2"), findsOneWidget);
      expect(find.text("Submit phase"), findsNothing);
    });
  });

  testWidgets("A student without a team is sent to the Team tab", (
    tester,
  ) async {
    final fake = api(teamId: null);
    await fake.run(() async {
      await open(tester);
      expect(find.text("No team yet"), findsOneWidget);
    });
    expect(fake.calls.length, 1);
  });

  testWidgets("Retry works after the team fails to load", (tester) async {
    final fake = api()..on("GET /Team/10", "", 500);
    await fake.run(() async {
      await open(tester);
      fake.on("GET /Team/10", teamJson());
      await tap(tester, find.text("Retry"));
      expect(find.text("Phase 1"), findsOneWidget);
    });
  });

  test("Services keep Arabic text", () async {
    final fake = FakeApi()
      ..on("GET /Team/10", {...teamJson(), "name": "فريق البرمجة"});
    await fake.run(() async {
      expect((await TeamService.getTeam(10)).name, "فريق البرمجة");
    });
  });
}
