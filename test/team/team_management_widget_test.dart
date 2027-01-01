import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  FakeApi api({String leaderId = "student-1"}) => FakeApi()
    ..on("GET /Project/student/student-1", [projectJson(teamId: 10)])
    ..on("GET /Team/10", teamJson(leaderId: leaderId))
    ..on("DELETE /Team/10/leader/student-1/member/student-2", "", 204)
    ..on("PATCH /Team/10/leader/student-1/newLeader/student-2", "", 204)
    ..on("DELETE /Team/10/student/student-1", "", 204);

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(tester, const TeamScreen());
    await tap(tester, find.text("Mobile Development"));
  }

  testWidgets('Leader removes a member after confirming', (tester) async {
    final fake = api();
    await fake.run(() async {
      await open(tester);
      expect(
        find.text("Transfer leadership before leaving the team."),
        findsOneWidget,
      );
      await tap(tester, find.byTooltip("Manage member"));
      await tap(tester, find.text("Remove member"));
      await tap(tester, find.text("Cancel"));
      expect(fake.calls.where((c) => c.startsWith("DELETE")), isEmpty);
      await tap(tester, find.byTooltip("Manage member"));
      await tap(tester, find.text("Remove member"));
      await tap(tester, find.text("Remove"));
      expect(find.text("Member removed"), findsOneWidget);
      expect(find.text("Name 2"), findsNothing);
    });
  });

  testWidgets('Leader transfers the leadership', (tester) async {
    await api().run(() async {
      await open(tester);
      await tap(tester, find.byTooltip("Manage member"));
      await tap(tester, find.text("Make team leader"));
      await tap(tester, find.text("Transfer"));
      expect(find.text("Team leader changed"), findsOneWidget);
      expect(find.byTooltip("Manage member"), findsNothing);
    });
  });

  testWidgets('A member can leave but not manage others', (tester) async {
    await api(leaderId: "student-2").run(() async {
      await open(tester);
      expect(find.byTooltip("Manage member"), findsNothing);
      await tap(tester, find.text("Leave team"));
      await tap(tester, find.text("Leave"));
      expect(find.text("You left the team"), findsOneWidget);
      expect(find.text("Create team"), findsOneWidget);
    });
  });
}
