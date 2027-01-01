import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_bloc.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_event.dart';
import 'package:appointments_projects_app/Home/View/Screens/home_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  FakeApi api() => FakeApi()
    ..on("GET /Project/student/student-1", [
      projectJson(teamId: 10),
      projectJson(id: 2, courseId: 3, course: "Databases"),
    ])
    ..on("GET /Team/10", teamJson())
    ..on(
      "GET /Project/course/2",
      courseProjectJson(milestones: [milestoneJson(1)]),
    );

  test('Only loads the details of the joined teams', () async {
    final fake = api();
    await fake.run(() async {
      final state = await dispatch(
        HomeSummaryBloc(uid: "student-1"),
        LoadHomeSummary(),
        (s) => s.status == enStatus.success,
      );
      expect(state.entries.length, 2);
      expect(state.entries.first.team!.name, "Code Builders");
      expect(state.entries.last.team, isNull);
    });
    expect(fake.calls.length, 3);
  });

  test('One failed course does not fail the others', () async {
    final fake = api()..on("GET /Team/10", "", 500);
    await fake.run(() async {
      final state = await dispatch(
        HomeSummaryBloc(uid: "student-1"),
        LoadHomeSummary(),
        (s) => s.status == enStatus.success,
      );
      expect(state.entries.length, 2);
      expect(state.entries.first.team, isNull);
    });
  });

  testWidgets('Student sees the teams and the next deadline', (tester) async {
    await api().run(() async {
      await pumpScreen(tester, const HomeScreen());
      expect(find.text("Code Builders"), findsOneWidget);
      expect(find.textContaining("Phase 1 · Due"), findsOneWidget);
      expect(find.text("No team joined yet"), findsOneWidget);
    });
  });

  testWidgets('A student without projects sees no sections', (tester) async {
    final fake = FakeApi()..on("GET /Project/student/student-1", []);
    await fake.run(() async {
      await pumpScreen(tester, const HomeScreen());
      expect(find.text("Your teams"), findsNothing);
      expect(find.text("Your projects"), findsNothing);
    });
  });

  testWidgets('A project without a team only shows the projects', (
    tester,
  ) async {
    final fake = FakeApi()
      ..on("GET /Project/student/student-1", [projectJson()]);
    await fake.run(() async {
      await pumpScreen(tester, const HomeScreen());
      expect(find.text("Your teams"), findsNothing);
      expect(find.text("Your projects"), findsOneWidget);
      expect(find.text("No team joined yet"), findsOneWidget);
    });
  });

  testWidgets('Retry loads the summary after a failure', (tester) async {
    final fake = FakeApi();
    await fake.run(() async {
      await pumpScreen(tester, const HomeScreen());
      expect(find.text("Unable to load your projects"), findsOneWidget);
      fake.on("GET /Project/student/student-1", [projectJson()]);
      await tap(tester, find.text("Retry"));
      expect(find.text("Your projects"), findsOneWidget);
    });
  });

  testWidgets('Guest home hides the student sections', (tester) async {
    final fake = FakeApi();
    await fake.run(() async {
      await pumpScreen(tester, const HomeScreen(), userType: enUserType.guest);
      expect(find.text("Your teams"), findsNothing);
      expect(find.textContaining("projects"), findsNothing);
    });
    expect(fake.calls, isEmpty);
  });
}
