import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';

final leaderJson = {"id": "student-1", "name": "Lina", "skills": []};

final saraJson = {
  "id": "student-2",
  "name": "Sara",
  "skills": [
    {"id": 1, "name": "Flutter"},
  ],
};

final yousefJson = {
  "id": "student-3",
  "name": "Yousef",
  "skills": [
    {"id": 2, "name": "SQL"},
  ],
};

Map<String, dynamic> createRequest(int id, Map<String, dynamic> student) {
  return {
    "id": id,
    "message": "Looking for a team",
    "createdAt": "2026-12-28T10:00:00",
    "student": student,
  };
}

http.Response jsonResponse(Object data, int status) {
  return http.Response(
    jsonEncode(data),
    status,
    headers: {"Content-Type": "application/json"},
  );
}

MemberSearchBloc createBloc() {
  return MemberSearchBloc(
    courseId: 1,
    profId: "prof-1",
    existingMemberIds: {"student-1"},
    teamId: 1,
    leaderId: "student-1",
  );
}

Future<MemberSearchState> dispatch(
  MemberSearchBloc bloc,
  MemberSearchEvent event,
  bool Function(MemberSearchState) condition,
) {
  final result = bloc.stream
      .firstWhere(condition)
      .timeout(const Duration(seconds: 5));

  bloc.add(event);

  return result;
}

void main() {
  test('Loads requests and students excluding existing members', () async {
    await http.runWithClient(
      () async {
        final bloc = createBloc();

        try {
          await dispatch(
            bloc,
            LoadMemberRequests(),
            (state) => state.requestsStatus == enStatus.success,
          );

          expect(bloc.state.requests.length, 1);
          expect(bloc.state.requests.single.student.name, "Sara");

          await dispatch(
            bloc,
            SearchMembers(name: "  Sara  "),
            (state) => state.searchStatus == enStatus.success,
          );

          expect(bloc.state.students.length, 1);
          expect(bloc.state.students.single.name, "Sara");

          // Loading search results must not remove team requests.

          expect(bloc.state.requests.length, 1);
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        expect(request.method, "GET");

        if (request.url.path ==
            "/api/TeamInvitation/request/course/1/prof/prof-1") {
          return jsonResponse([
            createRequest(1, leaderJson),
            createRequest(2, saraJson),
          ], 200);
        }

        if (request.url.path ==
            "/api/TeamInvitation/search/course/1/prof/prof-1") {
          expect(request.url.queryParameters["name"], "Sara");

          return jsonResponse([leaderJson, saraJson], 200);
        }

        return http.Response("Unexpected request", 404);
      }),
    );
  });

  test('Failed request loading can be retried', () async {
    int calls = 0;

    await http.runWithClient(
      () async {
        final bloc = createBloc();

        try {
          await dispatch(
            bloc,
            LoadMemberRequests(),
            (state) => state.requestsStatus == enStatus.failure,
          );

          expect(bloc.state.requestsErrorMessage, "Failed to load requests");

          await dispatch(
            bloc,
            LoadMemberRequests(),
            (state) => state.requestsStatus == enStatus.success,
          );

          expect(bloc.state.requestsErrorMessage, isNull);
          expect(bloc.state.requests.single.student.name, "Sara");
          expect(calls, 2);
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        calls++;

        if (calls == 1) {
          return http.Response("Failed to load requests", 500);
        }

        return jsonResponse([createRequest(2, saraJson)], 200);
      }),
    );
  });

  test('Older search response cannot replace newer results', () async {
    final oldResponse = Completer<http.Response>();
    final oldSearchStarted = Completer<void>();

    await http.runWithClient(
      () async {
        final bloc = createBloc();

        try {
          bloc.add(SearchMembers(name: "Sara"));

          await oldSearchStarted.future.timeout(const Duration(seconds: 5));

          await dispatch(
            bloc,
            SearchMembers(name: "Yousef"),
            (state) => state.searchStatus == enStatus.success,
          );

          expect(bloc.state.students.single.name, "Yousef");

          // The older response arrives after the newer response.

          oldResponse.complete(jsonResponse([saraJson], 200));

          await Future<void>.delayed(Duration.zero);

          expect(bloc.state.students.single.name, "Yousef");
        } finally {
          if (!oldResponse.isCompleted) {
            oldResponse.complete(jsonResponse([], 200));
          }

          await bloc.close();
        }
      },
      () => MockClient((request) async {
        final name = request.url.queryParameters["name"];

        if (name == "Sara") {
          oldSearchStarted.complete();
          return oldResponse.future;
        }

        if (name == "Yousef") {
          return jsonResponse([yousefJson], 200);
        }

        return http.Response("Unexpected search", 400);
      }),
    );
  });
}
