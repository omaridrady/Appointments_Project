import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

Map<String, dynamic> profTeam(int id, {bool late = false, bool size = false}) =>
    {
      "id": id,
      "name": "Team $id",
      "members": [
        {"studentId": "student-$id", "name": "Name $id"},
      ],
      "lastSubmission": null,
      "hasLateMilestone": late,
      "hasSizeProblem": size,
    };

const course = DtoProfCourse(courseId: 2, courseName: "Mobile Development");

void main() {
  const teams = "GET /Team/course/2/prof/prof-1";
  const random = "POST /Team/course/2/prof/prof-1/random/3";

  Future<ProfessorTeamBloc> open() async {
    final bloc = ProfessorTeamBloc(uid: "prof-1");
    await dispatch(
      bloc,
      SelectProfessorCourse(course: course),
      (s) => s.teamsStatus == enStatus.success,
    );
    return bloc;
  }

  test("Project DTO reads the milestones and a null professor", () {
    final project = DtoProject.fromJson({
      ...courseProjectJson(milestones: [milestoneJson(1)]),
      "profName": null,
    });
    expect(project.milestones.single.name, "Phase 1");
    expect(project.profName, isNull);
  });

  test("The teams with problems come first, then by number", () async {
    final api = FakeApi()
      ..on("GET /Project/course/2", courseProjectJson())
      ..on(teams, [profTeam(10), profTeam(2), profTeam(3, late: true)]);
    await api.run(() async {
      final bloc = await open();
      expect(bloc.state.teams.map((t) => t.id), [3, 2, 10]);
    });
  });

  test("Without a project the teams aren't requested", () async {
    final api = FakeApi();
    await api.run(() async {
      final bloc = await open();
      expect(bloc.state.project, isNull);
      expect(bloc.state.teams, isEmpty);
    });
    expect(api.count(teams), 0);
  });

  test("Random teams replace the list, a failure keeps it", () async {
    final api = FakeApi()
      ..on("GET /Project/course/2", courseProjectJson())
      ..on(teams, [profTeam(1)])
      ..on(random, "All the students have teams", 409);
    await api.run(() async {
      final bloc = await open();
      final event = AssignRandomTeams(courseId: 2, teamSize: 3);
      final failed = await dispatch(
        bloc,
        event,
        (s) => s.assignStatus == enStatus.failure,
      );
      expect(failed.teams.length, 1);
      expect(failed.errorMessage, "All the students have teams");
      api.on(random, [profTeam(1), profTeam(2)]);
      final assigned = await dispatch(
        bloc,
        event,
        (s) => s.assignStatus == enStatus.success,
      );
      expect(assigned.teams.length, 2);
    });
  });

  test("Failed courses show the error", () async {
    await FakeApi().run(() async {
      final state = await dispatch(
        ProfessorTeamBloc(uid: "prof-1"),
        LoadProfessorCourses(),
        (s) => s.coursesStatus == enStatus.failure,
      );
      expect(state.errorMessage, isNotNull);
    });
  });
}
