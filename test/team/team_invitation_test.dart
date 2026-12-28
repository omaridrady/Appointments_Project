import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/models/dto_team_invitation.dart';

final invitationJson = {
  "id": 10,
  "teamId": 1,
  "courseId": 1,
  "teamName": "Code Builders",
  "courseName": "Graduation Project",
  "leaderName": "Lina",
  "status": "pending",
  "createdAt": "2026-12-28T10:00:00.000",
};

final studentJson = {
  "id": "student-2",
  "name": "Sara",
  "skills": [
    {"id": 1, "name": "Flutter"},
  ],
};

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
    teamId: 1,
    leaderId: "student-1",
    existingMemberIds: {"student-1"},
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

Future<void> loadStudents(MemberSearchBloc bloc) async {
  await dispatch(
    bloc,
    SearchMembers(name: ""),
    (state) => state.searchStatus == enStatus.success,
  );
}

void main() {
  test('Invitation DTO parses API response and status', () {
    final invitation = DtoTeamInvitation.fromJson(invitationJson);

    expect(invitation.id, 10);
    expect(invitation.teamId, 1);
    expect(invitation.leaderName, "Lina");
    expect(invitation.status, InvitationStatus.pending);
    expect(invitation.toJson(), invitationJson);

    for (final status in InvitationStatus.values) {
      final result = DtoTeamInvitation.fromJson({
        ...invitationJson,
        "status": status.name,
      });

      expect(result.status, status);
    }
  });

  test('Successful invitation prevents duplicate sending', () async {
    int postCalls = 0;

    await http.runWithClient(
      () async {
        final bloc = createBloc();

        try {
          await loadStudents(bloc);

          await dispatch(
            bloc,
            SendInvitationToStudent(studentId: "student-2"),
            (state) => state.invitationStatus == enStatus.success,
          );

          expect(bloc.state.sentStudentIds, contains("student-2"));

          expect(bloc.state.invitingStudentId, isNull);
          expect(bloc.state.students.length, 1);
          expect(postCalls, 1);

          // Duplicate invitation.

          bloc.add(SendInvitationToStudent(studentId: "student-2"));

          // Current team member.

          bloc.add(SendInvitationToStudent(studentId: "student-1"));

          await Future<void>.delayed(Duration.zero);

          expect(postCalls, 1);
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        if (request.method == "GET" &&
            request.url.path ==
                "/api/TeamInvitation/search/course/1/prof/prof-1") {
          return jsonResponse([studentJson], 200);
        }

        if (request.method == "POST" &&
            request.url.path ==
                "/api/TeamInvitation/team/1/leader/student-1/student/student-2") {
          postCalls++;

          return jsonResponse(invitationJson, 200);
        }

        return http.Response("Unexpected request", 404);
      }),
    );
  });

  test('Failed invitation can be retried', () async {
    int postCalls = 0;

    await http.runWithClient(
      () async {
        final bloc = createBloc();

        try {
          await loadStudents(bloc);

          await dispatch(
            bloc,
            SendInvitationToStudent(studentId: "student-2"),
            (state) => state.invitationStatus == enStatus.failure,
          );

          expect(bloc.state.sentStudentIds, isEmpty);
          expect(bloc.state.invitingStudentId, isNull);

          expect(
            bloc.state.invitationErrorMessage,
            "Invitation could not be sent",
          );

          await dispatch(
            bloc,
            SendInvitationToStudent(studentId: "student-2"),
            (state) => state.invitationStatus == enStatus.success,
          );

          expect(bloc.state.sentStudentIds, contains("student-2"));

          expect(bloc.state.invitationErrorMessage, isNull);
          expect(postCalls, 2);
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        if (request.method == "GET") {
          return jsonResponse([studentJson], 200);
        }

        if (request.method == "POST" &&
            request.url.path ==
                "/api/TeamInvitation/team/1/leader/student-1/student/student-2") {
          postCalls++;

          if (postCalls == 1) {
            return http.Response("Invitation could not be sent", 409);
          }

          return jsonResponse(invitationJson, 200);
        }

        return http.Response("Unexpected request", 404);
      }),
    );
  });
}
