import 'dart:async';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

const search = "GET /TeamInvitation/search/course/2/prof/prof-1";
const requests = "GET /TeamInvitation/request/course/2/prof/prof-1";

MemberSearchBloc createBloc() => MemberSearchBloc(
  uid: "student-1",
  courseId: 2,
  profId: "prof-1",
  team: DtoTeam.fromJson(teamJson(members: ["student-1"])),
);

void main() {
  test('Hides the students who are already members', () async {
    final api = FakeApi()
      ..on(requests, [
        requestJson(),
        requestJson(id: 6, studentId: "student-3", name: "Yousef"),
      ])
      ..on(search, [
        studentJson("student-1", "Lina"),
        studentJson("student-2", "Sara"),
      ]);
    await api.run(() async {
      final bloc = createBloc();
      final loaded = await dispatch(
        bloc,
        LoadMemberRequests(),
        (s) => s.requestsStatus == enStatus.success,
      );
      expect(loaded.requests.single.student.name, "Yousef");
      final found = await dispatch(
        bloc,
        SearchMembers(name: ""),
        (s) => s.searchStatus == enStatus.success,
      );
      expect(found.students.single.name, "Sara");
    });
  });

  test('Failed requests can be loaded again', () async {
    final api = FakeApi();
    await api.run(() async {
      final bloc = createBloc();
      await dispatch(
        bloc,
        LoadMemberRequests(),
        (s) => s.requestsStatus == enStatus.failure,
      );
      api.on(requests, []);
      await dispatch(
        bloc,
        LoadMemberRequests(),
        (s) => s.requestsStatus == enStatus.success,
      );
    });
  });

  test('An older search never replaces a newer one', () async {
    final slow = Completer<void>();
    final api = FakeApi();
    api.routes[search] = (request) async {
      final name = request.url.queryParameters["name"]!;
      if (name == "old") await slow.future;
      return reply([studentJson("student-9", name)]);
    };
    await api.run(() async {
      final bloc = createBloc()..add(SearchMembers(name: "old"));
      await dispatch(
        bloc,
        SearchMembers(name: "new"),
        (s) => s.searchStatus == enStatus.success,
      );
      slow.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.students.single.name, "new");
    });
  });
}
