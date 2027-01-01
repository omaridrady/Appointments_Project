import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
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
  test('Leader changes the leader', () async {
    final api = FakeApi()
      ..on("GET /Team/10", teamJson())
      ..on("PATCH /Team/10/leader/student-1/newLeader/student-2", "", 204);
    await api.run(() async {
      final state = await dispatch(
        await openTeam(teamId: 10),
        ChangeTeamLeader(teamId: 10, newLeaderId: "student-2"),
        (s) => s.changeLeaderStatus == enStatus.success,
      );
      expect(state.team!.leaderId, "student-2");
      expect(state.team!.members.length, 2);
    });
  });

  test('Leader removes a member, then leaves', () async {
    final api = FakeApi()
      ..on("GET /Team/10", teamJson())
      ..on("DELETE /Team/10/leader/student-1/member/student-2", "", 204)
      ..on("DELETE /Team/10/student/student-1", "", 204);
    await api.run(() async {
      final bloc = await openTeam(teamId: 10);
      final removed = await dispatch(
        bloc,
        RemoveTeamMember(teamId: 10, studentId: "student-2"),
        (s) => s.removeMemberStatus == enStatus.success,
      );
      expect(removed.team!.members.single.studentId, "student-1");
      final left = await dispatch(
        bloc,
        LeaveTeam(teamId: 10),
        (s) => s.leaveTeamStatus == enStatus.success,
      );
      expect(left.team, isNull);
      expect(left.selectedProject!.teamId, isNull);
    });
  });

  test('A failed action keeps the team', () async {
    final api = FakeApi()
      ..on("GET /Team/10", teamJson())
      ..on("DELETE /Team/10/student/student-1", "Change the leader first", 409);
    await api.run(() async {
      final state = await dispatch(
        await openTeam(teamId: 10),
        LeaveTeam(teamId: 10),
        (s) => s.leaveTeamStatus == enStatus.failure,
      );
      expect(state.team!.members.length, 2);
      expect(state.errorMessage, "Change the leader first");
      expect(state.isBusy, isFalse);
    });
  });
}
