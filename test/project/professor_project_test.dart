import 'dart:convert';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/models/dto_create_milestone.dart';
import 'package:appointments_projects_app/models/dto_create_project.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

const course = DtoProfCourse(courseId: 2, courseName: "Mobile Development");

Future<ProfessorProjectBloc> openCourse() async {
  final bloc = ProfessorProjectBloc(uid: "prof-1");
  await dispatch(
    bloc,
    SelectProjectCourse(course: course),
    (s) => s.projectStatus == enStatus.success,
  );
  return bloc;
}

void main() {
  final milestone = DtoCreateMilestone(
    name: "New",
    description: "Details",
    deadLine: DateTime(2030),
  );

  test("Create DTOs use the field names of the API", () {
    const project = DtoCreateProject(minStudentNumber: 2, maxStudentNumber: 4);
    expect(project.toJson(), {"minStudentNumber": 2, "maxStudentNumber": 4});
    expect(milestone.toJson().keys, ["name", "description", "deadLine"]);
  });

  test("Creates a project when the course has none", () async {
    final api = FakeApi()
      ..on("POST /Project/course/2", courseProjectJson(), 201);
    await api.run(() async {
      final bloc = await openCourse();
      expect(bloc.state.project, isNull);
      final state = await dispatch(
        bloc,
        AddProject(
          project: const DtoCreateProject(
            minStudentNumber: 2,
            maxStudentNumber: 4,
          ),
          courseId: 2,
        ),
        (s) => s.addProjectStatus == enStatus.success,
      );
      expect(state.project!.id, 1);
    });
  });

  test("Each operation only changes its own status", () async {
    final api = FakeApi()
      ..on("GET /Project/course/2", courseProjectJson())
      ..on("PUT /Project/1", {...courseProjectJson(), "maxStudentNumber": 6})
      ..on("POST /Project/1/milestone", milestoneJson(5));
    await api.run(() async {
      final bloc = await openCourse();
      final edited = await dispatch(
        bloc,
        EditProject(
          id: 1,
          project: const DtoCreateProject(
            minStudentNumber: 2,
            maxStudentNumber: 6,
          ),
        ),
        (s) => s.editProjectStatus == enStatus.success,
      );
      expect(edited.project!.maxStudentNumber, 6);
      expect(edited.addMilestoneStatus, enStatus.initial);

      final added = await dispatch(
        bloc,
        AddMilestone(milestone: milestone, projectId: 1),
        (s) => s.addMilestoneStatus == enStatus.success,
      );
      expect(added.project!.milestones.single.id, 5);
      expect(added.project!.maxStudentNumber, 6);
      expect(added.deleteMilestoneStatus, enStatus.initial);
    });
  });

  test("Milestones stay sorted by deadline", () async {
    final api = FakeApi()
      ..on(
        "GET /Project/course/2",
        courseProjectJson(milestones: [milestoneJson(1, days: 20)]),
      )
      ..on("POST /Project/1/milestone", milestoneJson(2, days: 5))
      ..on("PUT /Project/milestone/2", milestoneJson(2, days: 30));
    await api.run(() async {
      final bloc = await openCourse();
      final added = await dispatch(
        bloc,
        AddMilestone(milestone: milestone, projectId: 1),
        (s) => s.addMilestoneStatus == enStatus.success,
      );
      expect(added.project!.milestones.map((m) => m.id), [2, 1]);
      final edited = await dispatch(
        bloc,
        EditMilestone(id: 2, milestone: milestone),
        (s) => s.editMilestoneStatus == enStatus.success,
      );
      expect(edited.project!.milestones.map((m) => m.id), [1, 2]);
    });
  });

  test("Delete removes it, and a rejected delete keeps it", () async {
    final api = FakeApi()
      ..on(
        "GET /Project/course/2",
        courseProjectJson(milestones: [milestoneJson(1), milestoneJson(2)]),
      )
      ..on("DELETE /Project/milestone/1", "It has submissions", 409)
      ..on("DELETE /Project/milestone/2", "", 204);
    await api.run(() async {
      final bloc = await openCourse();
      final rejected = await dispatch(
        bloc,
        DeleteMilestone(id: 1),
        (s) => s.deleteMilestoneStatus == enStatus.failure,
      );
      expect(rejected.project!.milestones.length, 2);
      expect(rejected.errorMessage, "It has submissions"); // the API's text
      final deleted = await dispatch(
        bloc,
        DeleteMilestone(id: 2),
        (s) => s.deleteMilestoneStatus == enStatus.success,
      );
      expect(deleted.project!.milestones.single.id, 1);
    });
  });

  test("jsonEncode keeps the local deadline", () {
    expect(jsonEncode(milestone.toJson()), contains("2030-01-01T00:00:00"));
  });
}
