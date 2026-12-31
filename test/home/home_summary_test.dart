import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_cubit.dart';
import 'package:appointments_projects_app/Home/View/Screens/home_screen.dart';
import 'package:appointments_projects_app/Home/View/Widgets/home_summary_container.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class _HomeApi {
  bool empty = false;
  bool hasTeam = true;
  bool member = true;
  bool listFails = false;
  bool detailsFail = false;
  int teamReads = 0;
  int projectReads = 0;

  http.Response json(Object body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'Content-Type': 'application/json'},
  );

  Future<http.Response> handle(http.Request request) async {
    expect(request.method, 'GET');
    final path = request.url.path;
    if (path.endsWith('/Project/student/student-1')) {
      if (listFails) return http.Response('', 500);
      return json([
        if (!empty)
          {
            'projectId': 10,
            'courseId': 1,
            'courseName': 'Graduation Project',
            'profName': 'Professor',
            'minStudentNumber': 2,
            'maxStudentNumber': 4,
            'teamId': hasTeam ? 20 : null,
          },
        if (!empty)
          {
            'projectId': 11,
            'courseId': 2,
            'courseName': 'Mobile Development',
            'profName': 'Professor',
            'minStudentNumber': 2,
            'maxStudentNumber': 4,
            'teamId': null,
          },
      ]);
    }
    if (path.endsWith('/Team/20')) {
      teamReads++;
      return json({
        'id': 20,
        'name': 'Team 1',
        'projectId': 10,
        'courseName': 'Graduation Project',
        'profName': 'Professor',
        'leaderId': 'student-2',
        'minStudentNumber': 2,
        'maxStudentNumber': 4,
        'members': [
          if (member) {'studentId': 'student-1', 'name': 'Lina'},
          {'studentId': 'student-2', 'name': 'Sara'},
        ],
      });
    }
    if (path.endsWith('/Project/course/1')) {
      projectReads++;
      if (detailsFail) return http.Response('', 500);
      return json({
        'id': 10,
        'courseId': 1,
        'courseName': 'Graduation Project',
        'minStudentNumber': 2,
        'maxStudentNumber': 4,
        'milestones': [],
      });
    }
    throw StateError('Unexpected request: $path');
  }
}

Future<void> _withSummary(
  _HomeApi api,
  Future<void> Function(HomeSummaryCubit cubit) body,
) async {
  await http.runWithClient(() async {
    final cubit = HomeSummaryCubit(userId: 'student-1');
    try {
      await body(cubit);
    } finally {
      await cubit.close();
    }
  }, () => MockClient(api.handle));
}

void main() {
  test('Loads all projects but only fetches joined team details', () async {
    final api = _HomeApi();
    await _withSummary(api, (cubit) async {
      await cubit.load();
      expect(cubit.state.status, enStatus.success);
      expect(cubit.state.entries, hasLength(2));
      expect(cubit.state.entries.first.team?.name, 'Team 1');
      expect(cubit.state.entries.first.project?.id, 10);
      expect(cubit.state.entries.last.team, isNull);
      expect(api.teamReads, 1);
      expect(api.projectReads, 1);
    });
  });

  test('No team does not trigger team or project detail calls', () async {
    final api = _HomeApi()..hasTeam = false;
    await _withSummary(api, (cubit) async {
      await cubit.load();
      expect(cubit.state.status, enStatus.success);
      expect(cubit.state.entries, hasLength(2));
      expect(api.teamReads, 0);
      expect(api.projectReads, 0);
    });
  });

  test('Stale membership prevents project detail request', () async {
    final api = _HomeApi()..member = false;
    await _withSummary(api, (cubit) async {
      await cubit.load();
      expect(cubit.state.entries.first.teamUnavailable, isTrue);
      expect(cubit.state.entries.first.project, isNull);
      expect(api.projectReads, 0);
    });
  });

  test('Project detail failure keeps the valid team visible', () async {
    final api = _HomeApi()..detailsFail = true;
    await _withSummary(api, (cubit) async {
      await cubit.load();
      expect(cubit.state.status, enStatus.success);
      expect(cubit.state.entries.first.team?.name, 'Team 1');
      expect(cubit.state.entries.first.projectUnavailable, isTrue);
      expect(cubit.state.entries.last.course.courseName, 'Mobile Development');
    });
  });

  test('Empty list differs from list failure', () async {
    final api = _HomeApi()..empty = true;
    await _withSummary(api, (cubit) async {
      await cubit.load();
      expect(cubit.state.status, enStatus.success);
      expect(cubit.state.entries, isEmpty);
      api.listFails = true;
      await cubit.load();
      expect(cubit.state.status, enStatus.failure);
    });
  });

  testWidgets('Empty and unjoined project states are distinguished', (
    tester,
  ) async {
    Widget screen(HomeSummaryState state) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: HomeSummaryContainer(state: state, onRetry: () {}),
        ),
      ),
    );
    await tester.pumpWidget(
      screen(const HomeSummaryState(status: enStatus.success)),
    );
    expect(find.text("You haven't joined a team yet."), findsOneWidget);
    expect(find.text('No course projects yet.'), findsOneWidget);

    await tester.pumpWidget(
      screen(
        HomeSummaryState(
          status: enStatus.success,
          entries: [
            HomeProjectSummary(
              course: DtoStudentProject(
                projectId: 10,
                courseId: 1,
                courseName: 'Graduation Project',
                profName: 'Professor',
                minStudentNumber: 2,
                maxStudentNumber: 4,
              ),
            ),
          ],
        ),
      ),
    );
    expect(find.text('Graduation Project'), findsOneWidget);
    expect(find.text('No team joined yet'), findsOneWidget);
    expect(find.text('No course projects yet.'), findsNothing);
  });

  testWidgets('Guest home hides student summary sections', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) =>
              AppointmentBloc(uid: 'guest-1', userType: enUserType.guest),
          child: HomeScreen(
            userId: 'guest-1',
            userType: enUserType.guest,
            isActive: true,
            onViewAll: () {},
          ),
        ),
      ),
    );
    expect(find.text('Next appointment'), findsOneWidget);
    expect(find.text('Your teams'), findsNothing);
    expect(find.text('Your projects'), findsNothing);
  });
}
