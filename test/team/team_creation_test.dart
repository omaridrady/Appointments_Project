import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/models/dto_create_team.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

final projectJson = {
  "projectId": 1,
  "courseId": 1,
  "courseName": "Mobile Development",
  "profName": "Dr. Ahmad",
  "minStudentNumber": 2,
  "maxStudentNumber": 4,
  "teamId": null,
  "profId": "prof-1",
};

final teamJson = {
  "id": 10,
  "name": "Code Builders",
  "projectId": 1,
  "courseName": "Mobile Development",
  "profName": "Dr. Ahmad",
  "leaderId": "student-1",
  "minStudentNumber": 2,
  "maxStudentNumber": 4,
  "members": [
    {"studentId": "student-1", "name": "Lina"},
  ],
};

final requestJson = {
  "id": 1,
  "message": "Looking for a team",
  "createdAt": "2026-12-28T10:00:00",
  "student": {
    "id": "student-1",
    "name": "Lina",
    "skills": [
      {"id": 1, "name": "Flutter"},
    ],
  },
};

http.Response jsonResponse(Object data, int status) {
  return http.Response(
    jsonEncode(data),
    status,
    headers: {"Content-Type": "application/json"},
  );
}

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

Future<void> selectCourse(TeamBloc bloc) async {
  await dispatch(
    bloc,
    LoadProjects(),
    (state) => state.status == enStatus.success,
  );

  await dispatch(
    bloc,
    SelectProject(project: bloc.state.projects.first),
    (state) => state.requestStatus == enStatus.success,
  );
}

void main() {
  test('Team DTOs match API JSON', () {
    const createTeam = DtoCreateTeam(name: "Code Builders");

    expect(createTeam.toJson(), {"name": "Code Builders"});

    final team = DtoTeam.fromJson(teamJson);

    expect(team.id, 10);
    expect(team.leaderId, "student-1");
    expect(team.members.length, 1);
    expect(team.members.first.name, "Lina");
    expect(team.maxStudentNumber, 4);
    expect(team.toJson(), teamJson);
  });

  test('Create team updates project and removes posted request', () async {
    int postCalls = 0;
    int getTeamCalls = 0;

    await http.runWithClient(
      () async {
        final bloc = TeamBloc(uid: "student-1");

        try {
          await selectCourse(bloc);

          expect(bloc.state.teamRequest, isNotNull);

          // Invalid team name must not call the API.

          await dispatch(
            bloc,
            AddTeam(projectId: 1, name: "   "),
            (state) => state.teamActionStatus == enStatus.failure,
          );

          expect(postCalls, 0);

          // Create a valid team.

          await dispatch(
            bloc,
            AddTeam(projectId: 1, name: " Code Builders "),
            (state) => state.teamActionStatus == enStatus.success,
          );

          expect(postCalls, 1);
          expect(bloc.state.team?.name, "Code Builders");
          expect(bloc.state.team?.leaderId, "student-1");
          expect(bloc.state.team?.members.length, 1);

          expect(bloc.state.selectedProject?.teamId, 10);
          expect(bloc.state.projects.first.teamId, 10);
          expect(bloc.state.teamRequest, isNull);
          expect(bloc.state.selectedProject?.profId, "prof-1");

          // Prevent creating a second team in the same project.

          bloc.add(AddTeam(projectId: 1, name: "Another team"));
          await Future<void>.delayed(Duration.zero);

          expect(postCalls, 1);

          // Selecting the course again loads the existing team.

          await dispatch(
            bloc,
            SelectProject(project: bloc.state.projects.first),
            (state) => state.teamStatus == enStatus.success,
          );

          expect(getTeamCalls, 1);
          expect(bloc.state.team?.id, 10);
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        final path = request.url.path;

        if (request.method == "GET" &&
            path == "/api/Project/student/student-1") {
          return jsonResponse([projectJson], 200);
        }

        if (request.method == "GET" &&
            path == "/api/TeamInvitation/request/course/1/student/student-1") {
          return jsonResponse(requestJson, 200);
        }

        if (request.method == "POST" &&
            path == "/api/Team/project/1/student/student-1") {
          postCalls++;

          expect(jsonDecode(request.body), {"name": "Code Builders"});

          return jsonResponse(teamJson, 201);
        }

        if (request.method == "GET" && path == "/api/Team/10") {
          getTeamCalls++;
          return jsonResponse(teamJson, 200);
        }

        return http.Response("Unexpected request", 404);
      }),
    );
  });

  test('Failed team creation preserves the posted request', () async {
    await http.runWithClient(
      () async {
        final bloc = TeamBloc(uid: "student-1");

        try {
          await selectCourse(bloc);

          await dispatch(
            bloc,
            AddTeam(projectId: 1, name: "Code Builders"),
            (state) => state.teamActionStatus == enStatus.failure,
          );

          expect(bloc.state.team, isNull);
          expect(bloc.state.selectedProject?.teamId, isNull);
          expect(bloc.state.teamRequest, isNotNull);

          expect(bloc.state.teamErrorMessage, "The student already has a team");
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        final path = request.url.path;

        if (request.method == "GET" &&
            path == "/api/Project/student/student-1") {
          return jsonResponse([projectJson], 200);
        }

        if (request.method == "GET" &&
            path == "/api/TeamInvitation/request/course/1/student/student-1") {
          return jsonResponse(requestJson, 200);
        }

        if (request.method == "POST" &&
            path == "/api/Team/project/1/student/student-1") {
          return http.Response("The student already has a team", 409);
        }

        return http.Response("Unexpected request", 404);
      }),
    );
  });
}
