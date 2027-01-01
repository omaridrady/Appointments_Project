import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_invitation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

const invite =
    "POST /TeamInvitation/team/10/leader/student-1/student/student-2";

MemberSearchBloc createBloc() => MemberSearchBloc(
  uid: "student-1",
  courseId: 2,
  profId: "prof-1",
  team: DtoTeam.fromJson(teamJson(members: ["student-1"])),
);

void main() {
  test('Invitation DTO reads the API response', () {
    final invitation = DtoTeamInvitation.fromJson(invitationJson(3));
    expect(invitation.teamName, "Team 3");
    expect(invitation.status, InvitationStatus.pending);
  });

  test('A sent invitation is remembered', () async {
    final api = FakeApi()..on(invite, invitationJson(1));
    await api.run(() async {
      final state = await dispatch(
        createBloc(),
        InviteStudent(studentId: "student-2"),
        (s) => s.inviteStatus == enStatus.success,
      );
      expect(state.invitedIds, {"student-2"});
      expect(state.invitingId, isNull);
    });
  });

  test('A failed invitation can be sent again', () async {
    final api = FakeApi()..on(invite, "Already invited", 409);
    await api.run(() async {
      final bloc = createBloc();
      final failed = await dispatch(
        bloc,
        InviteStudent(studentId: "student-2"),
        (s) => s.inviteStatus == enStatus.failure,
      );
      expect(failed.errorMessage, "Already invited");
      expect(failed.invitedIds, isEmpty);
      expect(failed.invitingId, isNull);
      api.on(invite, invitationJson(1));
      await dispatch(
        bloc,
        InviteStudent(studentId: "student-2"),
        (s) => s.inviteStatus == enStatus.success,
      );
    });
  });
}
