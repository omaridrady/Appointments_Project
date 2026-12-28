import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/models/dto_create_project.dart';
import 'package:appointments_projects_app/models/dto_create_milestone.dart';

Map<String, dynamic> milestoneJson(
  int id,
  String name,
  DateTime deadline, {
  String description = "Milestone details",
}) {
  return {
    "id": id,
    "name": name,
    "description": description,
    "createdAt": DateTime.now().toIso8601String(),
    "deadLine": deadline.toIso8601String(),
  };
}

class FakeProjectApi {
  bool hasProject = true;
  bool rejectDelete = false;

  int minSize = 2;
  int maxSize = 4;
  int nextMilestoneId = 101;

  final milestones = <Map<String, dynamic>>[];
  final writes = <http.Request>[];

  Map<String, dynamic> get project => {
    "id": 10,
    "courseId": 1,
    "courseName": "Graduation Project",
    "profName": null,
    "minStudentNumber": minSize,
    "maxStudentNumber": maxSize,
    "milestones": milestones,
  };

  http.Response jsonResponse(Object data, [int status = 200]) {
    return http.Response(
      jsonEncode(data),
      status,
      headers: {"Content-Type": "application/json"},
    );
  }

  Future<http.Response> handle(http.Request request) async {
    final method = request.method;
    final path = request.url.path;

    if (method != "GET") {
      writes.add(request);
    }

    if (method == "GET" && path.endsWith("/Course/prof/prof-1")) {
      return jsonResponse([
        {"courseId": 1, "courseName": "Graduation Project"},
      ]);
    }

    if (method == "GET" && path.endsWith("/Project/course/1")) {
      return hasProject ? jsonResponse(project) : http.Response("", 404);
    }

    if (method == "POST" && path.endsWith("/Project/course/1")) {
      if (hasProject) {
        return http.Response("Project already exists", 409);
      }

      final body = jsonDecode(request.body);

      minSize = body["minStudentNumber"];
      maxSize = body["maxStudentNumber"];
      hasProject = true;

      return jsonResponse(project, 201);
    }

    if (method == "PUT" && path.endsWith("/Project/10")) {
      final body = jsonDecode(request.body);

      minSize = body["minStudentNumber"];
      maxSize = body["maxStudentNumber"];

      return jsonResponse(project);
    }

    if (method == "POST" && path.endsWith("/Project/10/milestone")) {
      final body = jsonDecode(request.body);

      final item = <String, dynamic>{
        "id": nextMilestoneId++,
        "name": body["name"],
        "description": body["description"],
        "createdAt": DateTime.now().toIso8601String(),
        "deadLine": body["deadLine"],
      };

      milestones.add(item);

      return jsonResponse(item);
    }

    final match = RegExp(r'/Project/milestone/(\d+)$').firstMatch(path);

    if (match != null) {
      final id = int.parse(match.group(1)!);

      final index = milestones.indexWhere((item) => item["id"] == id);

      if (index == -1) {
        return http.Response("Milestone not found", 404);
      }

      if (method == "PUT") {
        final body = jsonDecode(request.body);

        milestones[index] = {
          ...milestones[index],
          "name": body["name"],
          "description": body["description"],
          "deadLine": body["deadLine"],
        };

        return jsonResponse(milestones[index]);
      }

      if (method == "DELETE") {
        if (rejectDelete) {
          return http.Response("The milestone already has submissions", 409);
        }

        milestones.removeAt(index);

        return http.Response("", 204);
      }
    }

    throw StateError("Unexpected request: $method $path");
  }
}

Future<void> withProjectBloc(
  FakeProjectApi api,
  Future<void> Function(ProfessorProjectBloc bloc) body,
) async {
  await http.runWithClient(() async {
    final bloc = ProfessorProjectBloc(uid: "prof-1");

    try {
      await body(bloc);
    } finally {
      await bloc.close();
    }
  }, () => MockClient(api.handle));
}

Future<ProfessorProjectState> dispatch(
  ProfessorProjectBloc bloc,
  ProfessorProjectEvent event,
  bool Function(ProfessorProjectState) predicate,
) {
  final result = bloc.stream
      .firstWhere(predicate)
      .timeout(const Duration(seconds: 5));

  bloc.add(event);

  return result;
}

Future<ProfessorProjectState> loadProject(ProfessorProjectBloc bloc) async {
  await dispatch(
    bloc,
    LoadProfessorProjectCourses(),
    (state) => state.coursesStatus == enStatus.success,
  );

  return dispatch(
    bloc,
    SelectProjectCourse(courseId: 1),
    (state) => state.projectStatus == enStatus.success,
  );
}

Future<ProfessorProjectState> runAction(
  ProfessorProjectBloc bloc,
  ProfessorProjectEvent event,
) {
  return dispatch(
    bloc,
    event,
    (state) =>
        state.actionStatus == enStatus.success ||
        state.actionStatus == enStatus.failure,
  );
}

void main() {
  test("Create DTOs serialize correct API fields", () {
    const project = DtoCreateProject(minStudentNumber: 2, maxStudentNumber: 4);

    final deadline = DateTime(2027, 2, 1, 23, 59);

    final milestone = DtoCreateMilestone(
      name: "Proposal",
      description: "Project proposal",
      deadLine: deadline,
    );

    expect(project.toJson(), {"minStudentNumber": 2, "maxStudentNumber": 4});

    expect(milestone.toJson(), {
      "name": "Proposal",
      "description": "Project proposal",
      "deadLine": deadline.toIso8601String(),
    });
  });

  test("Creates a project when the course has no project", () async {
    final api = FakeProjectApi()..hasProject = false;

    await withProjectBloc(api, (bloc) async {
      final initial = await loadProject(bloc);

      expect(initial.project, isNull);

      final state = await runAction(
        bloc,
        SaveProjectSettings(courseId: 1, minSize: 2, maxSize: 4),
      );

      expect(state.actionStatus, enStatus.success);
      expect(state.project?.id, 10);
      expect(state.project?.minStudentNumber, 2);
      expect(state.project?.maxStudentNumber, 4);
      expect(api.writes.single.method, "POST");
    });
  });

  test("Invalid team size is rejected before API call", () async {
    final api = FakeProjectApi();

    await withProjectBloc(api, (bloc) async {
      await loadProject(bloc);

      final state = await runAction(
        bloc,
        SaveProjectSettings(courseId: 1, projectId: 10, minSize: 5, maxSize: 2),
      );

      expect(state.actionStatus, enStatus.failure);
      expect(api.writes, isEmpty);
      expect(state.project?.minStudentNumber, 2);
    });
  });

  test("Updates project settings and preserves milestones", () async {
    final api = FakeProjectApi();

    api.milestones.add(
      milestoneJson(
        100,
        "Proposal",
        DateTime.now().add(const Duration(days: 5)),
      ),
    );

    await withProjectBloc(api, (bloc) async {
      await loadProject(bloc);

      final state = await runAction(
        bloc,
        SaveProjectSettings(courseId: 1, projectId: 10, minSize: 3, maxSize: 5),
      );

      expect(state.actionStatus, enStatus.success);
      expect(state.project?.minStudentNumber, 3);
      expect(state.project?.maxStudentNumber, 5);
      expect(state.project?.milestones.length, 1);
      expect(api.writes.single.method, "PUT");
    });
  });

  test("Adds milestone and sorts milestones by deadline", () async {
    final api = FakeProjectApi();

    api.milestones.add(
      milestoneJson(
        100,
        "Final submission",
        DateTime.now().add(const Duration(days: 20)),
      ),
    );

    await withProjectBloc(api, (bloc) async {
      await loadProject(bloc);

      final state = await runAction(
        bloc,
        SaveProjectMilestone(
          projectId: 10,
          name: "  Proposal  ",
          description: "  Initial proposal  ",
          deadLine: DateTime.now().add(const Duration(days: 5)),
        ),
      );

      expect(state.actionStatus, enStatus.success);

      expect(state.project!.milestones.map((item) => item.name).toList(), [
        "Proposal",
        "Final submission",
      ]);

      expect(state.project!.milestones.first.description, "Initial proposal");

      expect(api.writes.single.method, "POST");
    });
  });

  test("Rejects missing milestone data and past deadline", () async {
    final api = FakeProjectApi();

    await withProjectBloc(api, (bloc) async {
      await loadProject(bloc);

      final missing = await runAction(
        bloc,
        SaveProjectMilestone(
          projectId: 10,
          name: "",
          description: "Details",
          deadLine: DateTime.now().add(const Duration(days: 2)),
        ),
      );

      expect(missing.actionStatus, enStatus.failure);

      final past = await runAction(
        bloc,
        SaveProjectMilestone(
          projectId: 10,
          name: "Proposal",
          description: "Details",
          deadLine: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      expect(past.actionStatus, enStatus.failure);
      expect(past.actionError, contains("future"));
      expect(api.writes, isEmpty);
    });
  });

  test("Allows editing expired milestone with unchanged deadline", () async {
    final api = FakeProjectApi();
    final deadline = DateTime.now().subtract(const Duration(days: 5));

    api.milestones.add(milestoneJson(100, "Proposal", deadline));

    await withProjectBloc(api, (bloc) async {
      final initial = await loadProject(bloc);

      final state = await runAction(
        bloc,
        SaveProjectMilestone(
          projectId: 10,
          milestoneId: 100,
          name: "Updated proposal",
          description: "Updated details",
          deadLine: initial.project!.milestones.single.deadLine,
        ),
      );

      expect(state.actionStatus, enStatus.success);
      expect(state.project!.milestones.single.name, "Updated proposal");
      expect(api.writes.single.method, "PUT");
    });
  });

  test("Rejects changing milestone deadline to a past date", () async {
    final api = FakeProjectApi();

    api.milestones.add(
      milestoneJson(
        100,
        "Proposal",
        DateTime.now().add(const Duration(days: 5)),
      ),
    );

    await withProjectBloc(api, (bloc) async {
      await loadProject(bloc);

      final state = await runAction(
        bloc,
        SaveProjectMilestone(
          projectId: 10,
          milestoneId: 100,
          name: "Proposal",
          description: "Details",
          deadLine: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      expect(state.actionStatus, enStatus.failure);
      expect(api.writes, isEmpty);
    });
  });

  test("Deletes a milestone after API success", () async {
    final api = FakeProjectApi();

    api.milestones.add(
      milestoneJson(
        100,
        "Proposal",
        DateTime.now().add(const Duration(days: 5)),
      ),
    );

    await withProjectBloc(api, (bloc) async {
      await loadProject(bloc);

      final state = await runAction(
        bloc,
        DeleteProjectMilestone(projectId: 10, milestoneId: 100),
      );

      expect(state.actionStatus, enStatus.success);
      expect(state.project!.milestones, isEmpty);
      expect(api.writes.single.method, "DELETE");
    });
  });

  test("Preserves milestone when API rejects deletion", () async {
    final api = FakeProjectApi()..rejectDelete = true;

    api.milestones.add(
      milestoneJson(
        100,
        "Proposal",
        DateTime.now().add(const Duration(days: 5)),
      ),
    );

    await withProjectBloc(api, (bloc) async {
      await loadProject(bloc);

      final state = await runAction(
        bloc,
        DeleteProjectMilestone(projectId: 10, milestoneId: 100),
      );

      expect(state.actionStatus, enStatus.failure);
      expect(state.project!.milestones.length, 1);
      expect(state.actionError, contains("submissions"));
    });
  });
}
