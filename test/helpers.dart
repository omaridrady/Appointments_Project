import 'dart:async';
import 'dart:convert';

import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_state.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_bloc.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A small copy of the API for the tests: each route has its own answer, and
/// every request is saved in [calls], like "GET /Team/10".
class FakeApi {
  final routes = <String, FutureOr<http.Response> Function(http.Request)>{};
  final calls = <String>[];

  void on(String route, Object? body, [int status = 200]) =>
      routes[route] = (_) => reply(body, status);

  int count(String route) => calls.where((call) => call == route).length;

  /// Every request made inside [body] is answered by this fake API.
  Future<T> run<T>(Future<T> Function() body) => http.runWithClient(
    body,
    () => MockClient((request) async {
      final route =
          "${request.method} ${request.url.path.replaceFirst('/api', '')}";
      calls.add(route);
      final answer = routes[route];
      return answer == null ? http.Response("", 404) : await answer(request);
    }),
  );
}

http.Response reply(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(body is String ? body : jsonEncode(body)),
  status,
  headers: {"content-type": "application/json; charset=utf-8"},
);

/// Sends [event] and waits for the first state that matches [condition].
Future<S> dispatch<E, S>(Bloc<E, S> bloc, E event, bool Function(S) condition) {
  final result = bloc.stream
      .firstWhere(condition)
      .timeout(const Duration(seconds: 5));
  bloc.add(event);
  return result;
}

/// Opens [screen] for a signed in user.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  String userId = "student-1",
  enUserType userType = enUserType.student,
}) async {
  // A tall phone, so the lists build all their cards.
  tester.view.physicalSize = const Size(1200, 3600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SettingsBloc(
            savedSettings: SettingsState(userId: userId, userType: userType),
          ),
        ),
        BlocProvider(
          create: (_) => AppointmentBloc(uid: userId, userType: userType),
        ),
        BlocProvider(
          create: (_) => UserInfoBloc(uid: userId, userType: userType),
        ),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await settle(tester);
}

/// pumpAndSettle never ends while the red dot is animating, so pump instead.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

Map<String, dynamic> projectJson({
  int id = 1,
  int courseId = 2,
  String course = "Mobile Development",
  int? teamId,
}) => {
  "projectId": id,
  "courseId": courseId,
  "courseName": course,
  "profName": "Dr. Ahmad",
  "profId": "prof-1",
  "minStudentNumber": 2,
  "maxStudentNumber": 4,
  "teamId": teamId,
};

Map<String, dynamic> teamJson({
  int id = 10,
  int projectId = 1,
  String leaderId = "student-1",
  List<String> members = const ["student-1", "student-2"],
}) => {
  "id": id,
  "name": "Code Builders",
  "projectId": projectId,
  "courseName": "Mobile Development",
  "profName": "Dr. Ahmad",
  "leaderId": leaderId,
  "minStudentNumber": 2,
  "maxStudentNumber": 4,
  "members": [
    for (final id in members)
      {"studentId": id, "name": "Name ${id.split("-").last}"},
  ],
};

Map<String, dynamic> studentJson(String id, String name) => {
  "id": id,
  "name": name,
  "skills": [
    {"id": 1, "name": "Flutter"},
  ],
};

Map<String, dynamic> requestJson({
  int id = 5,
  String studentId = "student-1",
  String name = "Lina",
}) => {
  "id": id,
  "message": "Looking for a team",
  "createdAt": "2026-12-28T12:00:00",
  "student": studentJson(studentId, name),
};

Map<String, dynamic> invitationJson(int id, {int courseId = 2}) => {
  "id": id,
  "teamId": 10,
  "courseId": courseId,
  "teamName": "Team $id",
  "courseName": "Course $courseId",
  "leaderName": "Sara",
  "status": "pending",
  "createdAt": "2026-12-28T12:00:00",
};

String day(int days) =>
    DateTime.now().add(Duration(days: days)).toIso8601String();

Map<String, dynamic> milestoneJson(int id, {int days = 10, String? name}) => {
  "id": id,
  "name": name ?? "Phase $id",
  "description": "Details $id",
  "createdAt": "2026-12-28T12:00:00",
  "deadLine": day(days),
};

Map<String, dynamic> courseProjectJson({
  List<Map<String, dynamic>> milestones = const [],
}) => {
  "id": 1,
  "courseId": 2,
  "courseName": "Mobile Development",
  "profName": "Dr. Ahmad",
  "minStudentNumber": 2,
  "maxStudentNumber": 4,
  "milestones": milestones,
};

Map<String, dynamic> submissionJson({String? comment}) => {
  "id": 7,
  "description": "Our work",
  "profComment": comment,
  "createdAt": "2026-12-28T12:00:00",
  "files": [
    {"id": 3, "fileName": "report.pdf"},
  ],
};

/// A milestone as Submission/team/{id} returns it.
Map<String, dynamic> teamMilestoneJson(
  int id, {
  int days = 10,
  String status = "current",
  Map<String, dynamic>? submission,
}) => {
  ...milestoneJson(id, days: days),
  "status": status,
  "submission": submission,
};
