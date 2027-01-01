import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  FakeApi api(List<String> members, {String leaderId = "student-1"}) =>
      FakeApi()
        ..on("GET /Project/student/student-1", [projectJson(teamId: 10)])
        ..on("GET /Team/10", teamJson(members: members, leaderId: leaderId));

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(tester, const TeamScreen());
    await tap(tester, find.text("Mobile Development"));
  }

  testWidgets('Only a leader with a free place can find members', (
    tester,
  ) async {
    await api(["student-1", "student-2"]).run(() async {
      await open(tester);
      expect(find.text("Find members"), findsOneWidget);
    });
  });

  testWidgets('A full team has no search button', (tester) async {
    await api([for (var i = 1; i <= 4; i++) "student-$i"]).run(() async {
      await open(tester);
      expect(find.text("Team full"), findsOneWidget);
      expect(find.text("Find members"), findsNothing);
    });
  });

  testWidgets('A member who is not the leader has no search button', (
    tester,
  ) async {
    final fake = api(["student-1", "student-2"], leaderId: "student-2");
    await fake.run(() async {
      await open(tester);
      expect(find.text("Find members"), findsNothing);
    });
  });
}
