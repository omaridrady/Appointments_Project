import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/models/dto_create_team.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

Future<TeamBloc> openTeam({int? teamId, String uid = "student-1"}) async {
  final bloc = TeamBloc(uid: uid);
  await dispatch(
    bloc,
    SelectProject(
      project: DtoStudentProject.fromJson(projectJson(teamId: teamId)),
    ),
    (s) => s.selectStatus == enStatus.success,
  );
  return bloc;
}

void main() {
  test('Team DTOs match the API', () {
    final team = DtoTeam.fromJson(teamJson());
    expect(team.members.length, 2);
    expect(team.leaderId, "student-1");
    expect(DtoCreateTeam(name: "A").toJson(), {"name": "A"});
  });

  test('Creating a team removes the posted request', () async {
    final api = FakeApi()
      ..on(
        "GET /TeamInvitation/request/course/2/student/student-1",
        requestJson(),
      )
      ..on("POST /Team/project/1/student/student-1", teamJson(), 201);
    await api.run(() async {
      final bloc = await openTeam();
      expect(bloc.state.teamRequest, isNotNull);
      final state = await dispatch(
        bloc,
        AddTeam(projectId: 1, name: "Code Builders"),
        (s) => s.addTeamStatus == enStatus.success,
      );
      expect(state.team!.id, 10);
      expect(state.selectedProject!.teamId, 10);
      expect(state.teamRequest, isNull);
    });
  });

  test('A failed creation keeps the posted request', () async {
    final api = FakeApi()
      ..on(
        "GET /TeamInvitation/request/course/2/student/student-1",
        requestJson(),
      )
      ..on("POST /Team/project/1/student/student-1", "You have a team", 409);
    await api.run(() async {
      final state = await dispatch(
        await openTeam(),
        AddTeam(projectId: 1, name: "A"),
        (s) => s.addTeamStatus == enStatus.failure,
      );
      expect(state.teamRequest, isNotNull);
      expect(state.errorMessage, "You have a team");
    });
  });
}
