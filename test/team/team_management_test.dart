import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';

class TestTeamApi {
  final String uid;

  String leaderId = "student-1";
  int actionCalls = 0;
  bool failActions = false;

  final List<Map<String, dynamic>> members = [
    {"studentId": "student-1", "name": "Lina"},
    {"studentId": "student-2", "name": "Sara"},
  ];

  TestTeamApi(this.uid);

  http.Response jsonResponse(Object data, int status) {
    return http.Response(
      jsonEncode(data),
      status,
      headers: {"Content-Type": "application/json"},
    );
  }

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;

    if (request.method == "GET" && path == "/api/Project/student/$uid") {
      return jsonResponse([
        {
          "projectId": 1,
          "courseId": 1,
          "courseName": "Graduation Project",
          "profName": "Dr. Ahmad",
          "profId": "prof-1",
          "minStudentNumber": 2,
          "maxStudentNumber": 4,
          "teamId": members.any((member) => member["studentId"] == uid)
              ? 10
              : null,
        },
      ], 200);
    }

    if (request.method == "GET" && path == "/api/Team/10") {
      return jsonResponse({
        "id": 10,
        "name": "Code Builders",
        "projectId": 1,
        "courseName": "Graduation Project",
        "profName": "Dr. Ahmad",
        "minStudentNumber": 2,
        "maxStudentNumber": 4,
        "leaderId": leaderId,
        "members": members,
      }, 200);
    }

    if (request.method == "GET" &&
        path == "/api/TeamInvitation/request/course/1/student/$uid") {
      return http.Response("", 404);
    }

    if (request.method == "PATCH" &&
        path == "/api/Team/10/leader/student-1/newLeader/student-2") {
      actionCalls++;

      if (failActions) {
        return http.Response("Operation failed", 409);
      }

      leaderId = "student-2";

      return http.Response("", 204);
    }

    if (request.method == "DELETE" &&
        path == "/api/Team/10/leader/student-1/member/student-2") {
      actionCalls++;

      if (failActions) {
        return http.Response("Operation failed", 409);
      }

      members.removeWhere((member) => member["studentId"] == "student-2");

      return http.Response("", 204);
    }

    if (request.method == "DELETE" && path == "/api/Team/10/student/$uid") {
      actionCalls++;

      members.removeWhere((member) => member["studentId"] == uid);

      return http.Response("", 204);
    }

    return http.Response("Unexpected request", 404);
  }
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

Future<void> loadTeam(TeamBloc bloc) async {
  await dispatch(
    bloc,
    LoadProjects(),
    (state) => state.status == enStatus.success,
  );

  await dispatch(
    bloc,
    SelectProject(project: bloc.state.projects.first),
    (state) => state.teamStatus == enStatus.success && state.team != null,
  );
}

void main() {
  test('Leader can transfer leadership and loses leader permissions', () async {
    final api = TestTeamApi("student-1");

    await http.runWithClient(() async {
      final bloc = TeamBloc(uid: api.uid);

      try {
        await loadTeam(bloc);

        await dispatch(
          bloc,
          ChangeTeamLeader(teamId: 10, newLeaderId: "student-2"),
          (state) =>
              state.teamStatus == enStatus.success &&
              state.team?.leaderId == "student-2",
        );

        expect(bloc.state.team?.leaderId, "student-2");
        expect(api.actionCalls, 1);

        bloc.add(RemoveTeamMember(teamId: 10, studentId: "student-2"));

        await Future<void>.delayed(Duration.zero);

        expect(api.actionCalls, 1);
      } finally {
        await bloc.close();
      }
    }, () => MockClient(api.handle));
  });

  test(
    'Leader can remove a member and then leave a single-member team',
    () async {
      final api = TestTeamApi("student-1");

      await http.runWithClient(() async {
        final bloc = TeamBloc(uid: api.uid);

        try {
          await loadTeam(bloc);

          await dispatch(
            bloc,
            RemoveTeamMember(teamId: 10, studentId: "student-2"),
            (state) =>
                state.teamStatus == enStatus.success &&
                state.team?.members.length == 1,
          );

          expect(bloc.state.team?.members.length, 1);

          await dispatch(
            bloc,
            LeaveTeam(teamId: 10),
            (state) =>
                state.selectedProject != null &&
                state.selectedProject?.teamId == null &&
                state.requestStatus == enStatus.success,
          );

          expect(bloc.state.team, isNull);
          expect(api.actionCalls, 2);
        } finally {
          await bloc.close();
        }
      }, () => MockClient(api.handle));
    },
  );

  test('Regular member can leave the team', () async {
    final api = TestTeamApi("student-2");

    await http.runWithClient(() async {
      final bloc = TeamBloc(uid: api.uid);

      try {
        await loadTeam(bloc);

        await dispatch(
          bloc,
          LeaveTeam(teamId: 10),
          (state) =>
              state.selectedProject != null &&
              state.selectedProject?.teamId == null &&
              state.requestStatus == enStatus.success,
        );

        expect(bloc.state.team, isNull);
        expect(api.actionCalls, 1);
      } finally {
        await bloc.close();
      }
    }, () => MockClient(api.handle));
  });

  test('Leader cannot leave before transferring leadership', () async {
    final api = TestTeamApi("student-1");

    await http.runWithClient(() async {
      final bloc = TeamBloc(uid: api.uid);

      try {
        await loadTeam(bloc);

        await dispatch(
          bloc,
          LeaveTeam(teamId: 10),
          (state) => state.teamActionStatus == enStatus.failure,
        );

        expect(api.actionCalls, 0);
        expect(bloc.state.team?.members.length, 2);
      } finally {
        await bloc.close();
      }
    }, () => MockClient(api.handle));
  });

  test('Failed management action preserves existing team', () async {
    final api = TestTeamApi("student-1");
    api.failActions = true;

    await http.runWithClient(() async {
      final bloc = TeamBloc(uid: api.uid);

      try {
        await loadTeam(bloc);

        await dispatch(
          bloc,
          RemoveTeamMember(teamId: 10, studentId: "student-2"),
          (state) => state.teamActionStatus == enStatus.failure,
        );

        expect(bloc.state.team?.members.length, 2);
        expect(bloc.state.teamErrorMessage, "Operation failed");
      } finally {
        await bloc.close();
      }
    }, () => MockClient(api.handle));
  });
}
