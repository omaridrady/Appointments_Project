import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  Future<ReceivedInvitationsBloc> open() async {
    final bloc = ReceivedInvitationsBloc(uid: "student-1");
    await dispatch(
      bloc,
      LoadInvitations(),
      (s) => s.status == enStatus.success,
    );
    return bloc;
  }

  FakeApi api() => FakeApi()
    ..on("GET /TeamInvitation/student/student-1", [
      invitationJson(1),
      invitationJson(2),
      invitationJson(3, courseId: 4),
    ]);

  test('Accepting removes the invitations of the same course', () async {
    final fake = api()
      ..on("PATCH /TeamInvitation/1/student/student-1/accept", teamJson());
    await fake.run(() async {
      final state = await dispatch(
        await open(),
        AcceptInvitation(id: 1),
        (s) => s.acceptStatus == enStatus.success,
      );
      expect(state.acceptedTeam!.id, 10);
      expect(state.invitations.single.id, 3);
      expect(state.declineStatus, enStatus.initial);
    });
  });

  test('Declining removes only one invitation', () async {
    final fake = api()
      ..on("PATCH /TeamInvitation/2/student/student-1/decline", "", 204);
    await fake.run(() async {
      final state = await dispatch(
        await open(),
        DeclineInvitation(id: 2),
        (s) => s.declineStatus == enStatus.success,
      );
      expect(state.invitations.map((i) => i.id), [1, 3]);
      expect(state.acceptedTeam, isNull);
    });
  });

  test('A failed accept keeps the invitations', () async {
    final fake = api()
      ..on("PATCH /TeamInvitation/1/student/student-1/accept", "Full", 409);
    await fake.run(() async {
      final state = await dispatch(
        await open(),
        AcceptInvitation(id: 1),
        (s) => s.acceptStatus == enStatus.failure,
      );
      expect(state.invitations.length, 3);
      expect(state.processingId, isNull);
      expect(state.errorMessage, "Full");
    });
  });
}
