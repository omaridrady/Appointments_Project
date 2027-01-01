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
  test('Student loads the courses, posts a request and deletes it', () async {
    final api = FakeApi()
      ..on("GET /Project/student/student-1", [projectJson()])
      ..on(
        "POST /TeamInvitation/request/course/2/student/student-1",
        requestJson(),
        201,
      )
      ..on("DELETE /TeamInvitation/request/5/student/student-1", "", 204);
    await api.run(() async {
      final bloc = TeamBloc(uid: "student-1");
      final loaded = await dispatch(
        bloc,
        LoadProjects(),
        (s) => s.projectsStatus == enStatus.success,
      );
      final selected = await dispatch(
        bloc,
        SelectProject(project: loaded.projects.single),
        (s) => s.selectStatus == enStatus.success,
      );
      expect(selected.teamRequest, isNull);
      final added = await dispatch(
        bloc,
        AddTeamRequest(courseId: 2, message: "Looking for a team"),
        (s) => s.addRequestStatus == enStatus.success,
      );
      expect(added.teamRequest!.id, 5);
      expect(added.deleteRequestStatus, enStatus.initial);
      final deleted = await dispatch(
        bloc,
        DeleteTeamRequest(id: 5),
        (s) => s.deleteRequestStatus == enStatus.success,
      );
      expect(deleted.teamRequest, isNull);
    });
  });

  test('A conflict shows the reason of the API', () async {
    final api = FakeApi()
      ..on(
        "POST /TeamInvitation/request/course/2/student/student-1",
        "You already have a request",
        409,
      );
    await api.run(() async {
      final state = await dispatch(
        await openTeam(),
        AddTeamRequest(courseId: 2, message: "Hi"),
        (s) => s.addRequestStatus == enStatus.failure,
      );
      expect(state.errorMessage, "You already have a request");
    });
  });
}
