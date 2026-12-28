import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';
import 'package:appointments_projects_app/models/dto_create_team_request.dart';

Future<TeamState> dispatch(
  TeamBloc bloc,
  TeamEvent event,
  bool Function(TeamState) condition,
) {
  final result = bloc.stream
      .firstWhere(condition)
      .timeout(const Duration(seconds: 5));

  bloc.add(event);

  return result;
}

void main() {
  final projectJson = {
    "projectId": 1,
    "courseId": 2,
    "courseName": "Mobile Development",
    "profName": "Dr. Ahmad",
    "minStudentNumber": 2,
    "maxStudentNumber": 4,
    "teamId": null,
  };

  final requestJson = {
    "id": 5,
    "message": "Looking for a team",
    "createdAt": "2026-12-28T12:00:00",
    "student": {
      "id": "student-1",
      "name": "Test Student",
      "skills": [
        {"id": 1, "name": "Flutter"},
      ],
    },
  };

  test('Student loads courses, creates and deletes a request', () async {
    bool hasRequest = false;
    final calls = <String>[];

    await http.runWithClient(
      () async {
        final bloc = TeamBloc(uid: "student-1");

        try {
          final loaded = await dispatch(
            bloc,
            LoadProjects(),
            (state) => state.status == enStatus.success,
          );

          expect(loaded.projects.length, 1);

          final project = loaded.projects.first;

          final selected = await dispatch(
            bloc,
            SelectProject(project: project),
            (state) => state.requestStatus == enStatus.success,
          );

          expect(selected.teamRequest, isNull);

          final invalid = await dispatch(
            bloc,
            AddTeamRequest(courseId: 2, message: " "),
            (state) => state.requestActionStatus == enStatus.failure,
          );

          expect(invalid.teamRequest, isNull);

          final added = await dispatch(
            bloc,
            AddTeamRequest(courseId: 2, message: "Looking for a team"),
            (state) => state.requestActionStatus == enStatus.success,
          );

          expect(added.teamRequest?.id, 5);

          final reloaded = await dispatch(
            bloc,
            SelectProject(project: project),
            (state) => state.requestStatus == enStatus.success,
          );

          expect(reloaded.teamRequest?.id, 5);

          final deleted = await dispatch(
            bloc,
            DeleteTeamRequest(id: 5),
            (state) => state.requestActionStatus == enStatus.success,
          );

          expect(deleted.teamRequest, isNull);

          expect(calls.where((call) => call.startsWith("POST")).length, 1);
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        final path = request.url.path;
        calls.add("${request.method} $path");

        if (request.method == "GET" &&
            path == "/api/Project/student/student-1") {
          return http.Response(jsonEncode([projectJson]), 200);
        }

        if (path == "/api/TeamInvitation/request/course/2/student/student-1") {
          if (request.method == "GET") {
            return hasRequest
                ? http.Response(jsonEncode(requestJson), 200)
                : http.Response("", 404);
          }

          if (request.method == "POST") {
            expect(jsonDecode(request.body), {"message": "Looking for a team"});

            hasRequest = true;

            return http.Response(jsonEncode(requestJson), 201);
          }
        }

        if (request.method == "DELETE" &&
            path == "/api/TeamInvitation/request/5/student/student-1") {
          hasRequest = false;

          return http.Response("", 204);
        }

        throw StateError("Unexpected request: ${request.url}");
      }),
    );

    expect(hasRequest, isFalse);
  });

  test('Team request conflict returns an exception', () async {
    await expectLater(
      http.runWithClient(
        () => TeamInvitationService.addRequest(
          DtoCreateTeamRequest(message: "Looking for a team"),
          2,
          "student-1",
        ),
        () => MockClient(
          (_) async => http.Response("Already has a request", 409),
        ),
      ),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          "message",
          contains("Already has a request"),
        ),
      ),
    );
  });
}
