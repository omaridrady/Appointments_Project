import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_state.dart';

class FakeStudentProjectApi {
  bool hasTeam = true;
  bool isMember = true;
  bool projectExists = true;
  bool failProjects = false;

  int teamReads = 0;
  int projectReads = 0;

  http.Response jsonResponse(Object data) {
    return http.Response(
      jsonEncode(data),
      200,
      headers: {"Content-Type": "application/json"},
    );
  }

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;

    if (request.method == "GET" &&
        path.endsWith("/Project/student/student-1")) {
      if (failProjects) {
        return http.Response("Failed to load projects", 500);
      }

      return jsonResponse([
        {
          "projectId": 10,
          "courseId": 1,
          "courseName": "Graduation Project",
          "profName": "Dr. Ahmad Saleh",
          "profId": "prof-1",
          "minStudentNumber": 2,
          "maxStudentNumber": 4,
          "teamId": hasTeam ? 20 : null,
        },
      ]);
    }

    if (request.method == "GET" && path.endsWith("/Team/20")) {
      teamReads++;

      return jsonResponse({
        "id": 20,
        "name": "Team Alpha",
        "projectId": 10,
        "courseName": "Graduation Project",
        "profName": "Dr. Ahmad Saleh",
        "leaderId": "student-2",
        "minStudentNumber": 2,
        "maxStudentNumber": 4,
        "members": [
          if (isMember) {"studentId": "student-1", "name": "Lina Haddad"},
          {"studentId": "student-2", "name": "Sara Ahmad"},
        ],
      });
    }

    if (request.method == "GET" && path.endsWith("/Project/course/1")) {
      projectReads++;

      if (!projectExists) {
        return http.Response("", 404);
      }

      return jsonResponse({
        "id": 10,
        "courseId": 1,
        "courseName": "Graduation Project",
        "profName": null,
        "minStudentNumber": 2,
        "maxStudentNumber": 4,
        "milestones": [
          {
            "id": 100,
            "name": "Project proposal",
            "description": "Submit the initial project proposal",
            "createdAt": DateTime.now().toIso8601String(),
            "deadLine": DateTime.now()
                .add(const Duration(days: 10))
                .toIso8601String(),
          },
        ],
      });
    }

    throw StateError("Unexpected request: ${request.method} $path");
  }
}

Future<void> withStudentProjectBloc(
  FakeStudentProjectApi api,
  Future<void> Function(StudentProjectBloc bloc) body,
) async {
  await http.runWithClient(() async {
    final bloc = StudentProjectBloc(uid: "student-1");

    try {
      await body(bloc);
    } finally {
      await bloc.close();
    }
  }, () => MockClient(api.handle));
}

Future<StudentProjectState> dispatch(
  StudentProjectBloc bloc,
  StudentProjectEvent event,
  bool Function(StudentProjectState) predicate,
) {
  final result = bloc.stream
      .firstWhere(predicate)
      .timeout(const Duration(seconds: 5));

  bloc.add(event);

  return result;
}

Future<StudentProjectState> loadProjects(StudentProjectBloc bloc) {
  return dispatch(
    bloc,
    LoadStudentProjects(),
    (state) => state.status == enStatus.success,
  );
}

Future<StudentProjectState> selectProject(StudentProjectBloc bloc) {
  return dispatch(
    bloc,
    SelectStudentProject(projectId: 10),
    (state) =>
        state.projectStatus == enStatus.success ||
        state.projectStatus == enStatus.failure,
  );
}

void main() {
  test("Loads student enrolled projects", () async {
    final api = FakeStudentProjectApi();

    await withStudentProjectBloc(api, (bloc) async {
      final state = await loadProjects(bloc);

      expect(state.projects.length, 1);
      expect(state.projects.single.projectId, 10);
      expect(state.projects.single.teamId, 20);
      expect(state.selectedProject, isNull);
    });
  });

  test("Student without team does not load team details", () async {
    final api = FakeStudentProjectApi()..hasTeam = false;

    await withStudentProjectBloc(api, (bloc) async {
      await loadProjects(bloc);

      final state = await selectProject(bloc);

      expect(state.projectStatus, enStatus.success);
      expect(state.selectedProject?.teamId, isNull);
      expect(state.project, isNull);
      expect(state.team, isNull);
      expect(api.teamReads, 0);
      expect(api.projectReads, 0);
    });
  });

  test("Loads team and project phases for a team member", () async {
    final api = FakeStudentProjectApi();

    await withStudentProjectBloc(api, (bloc) async {
      await loadProjects(bloc);

      final state = await selectProject(bloc);

      expect(state.projectStatus, enStatus.success);
      expect(state.team?.name, "Team Alpha");
      expect(state.team?.members.length, 2);
      expect(state.project?.milestones.length, 1);

      expect(state.project!.milestones.single.name, "Project proposal");

      expect(api.teamReads, 1);
      expect(api.projectReads, 1);
    });
  });

  test("Rejects stale membership when student is removed", () async {
    final api = FakeStudentProjectApi()..isMember = false;

    await withStudentProjectBloc(api, (bloc) async {
      await loadProjects(bloc);

      final state = await selectProject(bloc);

      expect(state.projectStatus, enStatus.failure);
      expect(state.team, isNull);
      expect(state.project, isNull);
      expect(state.projectErrorMessage, contains("membership has changed"));

      expect(api.projectReads, 0);
    });
  });

  test("Handles unavailable project details", () async {
    final api = FakeStudentProjectApi()..projectExists = false;

    await withStudentProjectBloc(api, (bloc) async {
      await loadProjects(bloc);

      final state = await selectProject(bloc);

      expect(state.projectStatus, enStatus.failure);
      expect(state.project, isNull);
      expect(state.team, isNull);

      expect(
        state.projectErrorMessage,
        "Project details are no longer available",
      );
    });
  });

  test("Handles failure when loading student projects", () async {
    final api = FakeStudentProjectApi()..failProjects = true;

    await withStudentProjectBloc(api, (bloc) async {
      final state = await dispatch(
        bloc,
        LoadStudentProjects(),
        (state) => state.status == enStatus.failure,
      );

      expect(state.projects, isEmpty);
      expect(state.errorMessage, "Failed to load projects");
      expect(state.isBusy, isFalse);
    });
  });
}
