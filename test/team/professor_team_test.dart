import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/models/dto_project.dart';

final projectJson = <String, dynamic>{
  "id": 10,
  "courseId": 1,
  "courseName": "Graduation Project",
  "profName": null,
  "minStudentNumber": 2,
  "maxStudentNumber": 4,
  "milestones": [
    {
      "id": 100,
      "name": "Proposal",
      "description": "Submit the project proposal",
      "createdAt": "2026-12-01T10:00:00",
      "deadLine": "2027-01-20T23:59:00",
    },
  ],
};

Map<String, dynamic> teamJson(
  int id,
  String name, {
  bool hasLateMilestone = false,
  bool hasSizeProblem = false,
}) {
  return {
    "id": id,
    "name": name,
    "members": [
      {"studentId": "student-$id", "name": "Student $id"},
    ],
    "lastSubmission": null,
    "hasLateMilestone": hasLateMilestone,
    "hasSizeProblem": hasSizeProblem,
  };
}

class FakeProfessorApi {
  bool noProject = false;
  bool failAssignment = false;
  bool failCourses = false;

  int assignmentCalls = 0;
  int teamReads = 0;

  final teams = [
    teamJson(1, "Zeta"),
    teamJson(2, "Alpha", hasSizeProblem: true),
  ];

  http.Response jsonResponse(Object data) {
    return http.Response(
      jsonEncode(data),
      200,
      headers: {"Content-Type": "application/json"},
    );
  }

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;

    if (request.method == "GET" && path.endsWith("/Course/prof/prof-1")) {
      if (failCourses) {
        return http.Response("Failed to load courses", 500);
      }

      return jsonResponse([
        {"courseId": 1, "courseName": "Graduation Project"},
      ]);
    }

    if (request.method == "GET" && path.endsWith("/Project/course/1")) {
      if (noProject) {
        return http.Response("", 404);
      }

      return jsonResponse(projectJson);
    }

    if (request.method == "GET" &&
        path.endsWith("/Team/course/1/prof/prof-1")) {
      teamReads++;
      return jsonResponse(teams);
    }

    if (request.method == "POST" &&
        path.endsWith("/Team/course/1/prof/prof-1/random/3")) {
      assignmentCalls++;

      if (failAssignment) {
        return http.Response("Assignment failed", 409);
      }

      teams.add(teamJson(3, "Beta"));

      return jsonResponse(teams);
    }

    throw StateError("Unexpected request: ${request.method} $path");
  }
}

Future<void> withProfessorBloc(
  Future<void> Function(ProfessorTeamBloc bloc, FakeProfessorApi api) body,
) async {
  final api = FakeProfessorApi();

  await http.runWithClient(() async {
    final bloc = ProfessorTeamBloc(uid: "prof-1");

    try {
      await body(bloc, api);
    } finally {
      await bloc.close();
    }
  }, () => MockClient(api.handle));
}

Future<ProfessorTeamState> dispatch(
  ProfessorTeamBloc bloc,
  ProfessorTeamEvent event,
  bool Function(ProfessorTeamState) predicate,
) {
  final result = bloc.stream
      .firstWhere(predicate)
      .timeout(const Duration(seconds: 5));

  bloc.add(event);

  return result;
}

Future<ProfessorTeamState> loadCourse(ProfessorTeamBloc bloc) async {
  await dispatch(
    bloc,
    LoadProfessorCourses(),
    (state) => state.coursesStatus == enStatus.success,
  );

  return dispatch(
    bloc,
    SelectProfessorCourse(courseId: 1),
    (state) => state.courseStatus == enStatus.success,
  );
}

void main() {
  test("Project DTO parses milestones and nullable professor name", () {
    final project = DtoProject.fromJson(projectJson);

    expect(project.id, 10);
    expect(project.profName, isNull);
    expect(project.minStudentNumber, 2);
    expect(project.maxStudentNumber, 4);
    expect(project.milestones.single.name, "Proposal");

    expect(project.milestones.single.deadLine, DateTime(2027, 1, 20, 23, 59));
  });

  test("Loads professor courses and prioritizes problematic teams", () async {
    await withProfessorBloc((bloc, api) async {
      final state = await loadCourse(bloc);

      expect(state.courses.single.courseId, 1);
      expect(state.selectedCourse?.courseName, "Graduation Project");
      expect(state.project?.id, 10);
      expect(state.teams.map((team) => team.id), [2, 1]);
      expect(state.teams.first.hasProblems, isTrue);
      expect(state.canAssign, isTrue);
      expect(api.teamReads, 1);
    });
  });

  test("Course without a project disables assignment", () async {
    await withProfessorBloc((bloc, api) async {
      api.noProject = true;

      final state = await loadCourse(bloc);

      expect(state.project, isNull);
      expect(state.teams, isEmpty);
      expect(state.canAssign, isFalse);
      expect(api.teamReads, 0);
    });
  });

  test("Random assignment updates and sorts teams", () async {
    await withProfessorBloc((bloc, api) async {
      await loadCourse(bloc);

      final state = await dispatch(
        bloc,
        AssignRemainingStudents(courseId: 1, teamSize: 3),
        (state) => state.assignmentStatus == enStatus.success,
      );

      expect(api.assignmentCalls, 1);
      expect(state.teams.map((team) => team.id), [2, 3, 1]);
      expect(state.teams.length, 3);
      expect(state.isBusy, isFalse);
    });
  });

  test("Invalid team size does not call assignment API", () async {
    await withProfessorBloc((bloc, api) async {
      await loadCourse(bloc);

      final state = await dispatch(
        bloc,
        AssignRemainingStudents(courseId: 1, teamSize: 5),
        (state) => state.assignmentStatus == enStatus.failure,
      );

      expect(api.assignmentCalls, 0);
      expect(state.assignmentError, contains("between 2 and 4"));
      expect(state.teams.length, 2);
    });
  });

  test("Failed assignment preserves existing teams", () async {
    await withProfessorBloc((bloc, api) async {
      api.failAssignment = true;

      await loadCourse(bloc);

      final state = await dispatch(
        bloc,
        AssignRemainingStudents(courseId: 1, teamSize: 3),
        (state) => state.assignmentStatus == enStatus.failure,
      );

      expect(api.assignmentCalls, 1);
      expect(state.assignmentError, "Assignment failed");
      expect(state.teams.map((team) => team.id), [2, 1]);
      expect(state.canAssign, isTrue);
    });
  });

  test("Failed course loading exposes error state", () async {
    await withProfessorBloc((bloc, api) async {
      api.failCourses = true;

      final state = await dispatch(
        bloc,
        LoadProfessorCourses(),
        (state) => state.coursesStatus == enStatus.failure,
      );

      expect(state.courses, isEmpty);
      expect(state.coursesError, "Failed to load courses");
      expect(state.isBusy, isFalse);
      expect(state.canAssign, isFalse);
    });
  });
}
