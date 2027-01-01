import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  test("Loads the projects, then the team of the selected one", () async {
    final api = FakeApi()
      ..on("GET /Project/student/student-1", [
        projectJson(teamId: 10),
        projectJson(id: 2),
      ])
      ..on("GET /Team/10", teamJson());
    await api.run(() async {
      final bloc = StudentProjectBloc(uid: "student-1");
      final loaded = await dispatch(
        bloc,
        LoadStudentProjects(),
        (s) => s.projectsStatus == enStatus.success,
      );
      final withTeam = await dispatch(
        bloc,
        SelectStudentProject(project: loaded.projects.first),
        (s) => s.teamStatus == enStatus.success,
      );
      expect(withTeam.team!.name, "Code Builders");
      final withoutTeam = await dispatch(
        bloc,
        SelectStudentProject(project: loaded.projects.last),
        (s) => s.teamStatus == enStatus.success,
      );
      expect(withoutTeam.team, isNull);
    });
    expect(api.count("GET /Team/10"), 1);
  });

  test("Handles the failures of the projects and of the team", () async {
    await FakeApi().run(() async {
      final bloc = StudentProjectBloc(uid: "student-1");
      final projects = await dispatch(
        bloc,
        LoadStudentProjects(),
        (s) => s.projectsStatus == enStatus.failure,
      );
      expect(projects.errorMessage, isNotNull);
      await dispatch(
        bloc,
        SelectStudentProject(
          project: DtoStudentProject.fromJson(projectJson(teamId: 10)),
        ),
        (s) => s.teamStatus == enStatus.failure,
      );
    });
  });
}
