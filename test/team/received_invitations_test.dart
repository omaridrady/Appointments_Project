import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';

Map<String, dynamic> invitationJson(int id, int courseId) {
  return {
    "id": id,
    "teamId": id,
    "courseId": courseId,
    "teamName": "Team $id",
    "courseName": courseId == 1 ? "Graduation Project" : "Mobile Development",
    "leaderName": "Lina",
    "status": "pending",
    "createdAt": "2026-12-28T10:00:00.000",
  };
}

final invitationsJson = [
  invitationJson(1, 1),
  invitationJson(2, 1),
  invitationJson(3, 2),
];

final teamJson = {
  "id": 1,
  "name": "Team 1",
  "projectId": 1,
  "courseName": "Graduation Project",
  "profName": "Dr. Ahmad",
  "leaderId": "student-1",
  "minStudentNumber": 2,
  "maxStudentNumber": 4,
  "members": [
    {"studentId": "student-1", "name": "Lina"},
    {"studentId": "student-2", "name": "Sara"},
  ],
};

http.Response jsonResponse(Object data, int status) {
  return http.Response(
    jsonEncode(data),
    status,
    headers: {"Content-Type": "application/json"},
  );
}

Future<ReceivedInvitationsState> dispatch(
  ReceivedInvitationsBloc bloc,
  ReceivedInvitationsEvent event,
  bool Function(ReceivedInvitationsState) condition,
) {
  final result = bloc.stream
      .firstWhere(condition)
      .timeout(const Duration(seconds: 5));

  bloc.add(event);

  return result;
}

Future<void> loadInvitations(ReceivedInvitationsBloc bloc) async {
  await dispatch(
    bloc,
    LoadReceivedInvitations(),
    (state) => state.status == enStatus.success,
  );
}

void main() {
  test(
    'Accepting an invitation joins the team and removes same-course invitations',
    () async {
      await http.runWithClient(
        () async {
          final bloc = ReceivedInvitationsBloc(uid: "student-2");

          try {
            await loadInvitations(bloc);

            expect(bloc.state.invitations.length, 3);

            await dispatch(
              bloc,
              AcceptReceivedInvitation(id: 1),
              (state) => state.actionStatus == enStatus.success,
            );

            expect(bloc.state.acceptedTeam?.id, 1);
            expect(bloc.state.acceptedTeam?.members.length, 2);

            expect(bloc.state.invitations.map((item) => item.id), [3]);

            expect(bloc.state.processingInvitationId, isNull);
          } finally {
            await bloc.close();
          }
        },
        () => MockClient((request) async {
          if (request.method == "GET" &&
              request.url.path == "/api/TeamInvitation/student/student-2") {
            return jsonResponse(invitationsJson, 200);
          }

          if (request.method == "PATCH" &&
              request.url.path ==
                  "/api/TeamInvitation/1/student/student-2/accept") {
            return jsonResponse(teamJson, 200);
          }

          return http.Response("Unexpected request", 404);
        }),
      );
    },
  );

  test('Declining removes only the selected invitation', () async {
    await http.runWithClient(
      () async {
        final bloc = ReceivedInvitationsBloc(uid: "student-2");

        try {
          await loadInvitations(bloc);

          await dispatch(
            bloc,
            DeclineReceivedInvitation(id: 1),
            (state) => state.actionStatus == enStatus.success,
          );

          expect(bloc.state.acceptedTeam, isNull);

          expect(bloc.state.invitations.map((item) => item.id), [2, 3]);
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        if (request.method == "GET" &&
            request.url.path == "/api/TeamInvitation/student/student-2") {
          return jsonResponse(invitationsJson, 200);
        }

        if (request.method == "PATCH" &&
            request.url.path ==
                "/api/TeamInvitation/1/student/student-2/decline") {
          return http.Response("", 204);
        }

        return http.Response("Unexpected request", 404);
      }),
    );
  });

  test('Failed acceptance preserves pending invitations', () async {
    await http.runWithClient(
      () async {
        final bloc = ReceivedInvitationsBloc(uid: "student-2");

        try {
          await loadInvitations(bloc);

          await dispatch(
            bloc,
            AcceptReceivedInvitation(id: 1),
            (state) => state.actionStatus == enStatus.failure,
          );

          expect(bloc.state.acceptedTeam, isNull);
          expect(bloc.state.invitations.length, 3);
          expect(bloc.state.processingInvitationId, isNull);

          expect(bloc.state.actionErrorMessage, "The team is full");
        } finally {
          await bloc.close();
        }
      },
      () => MockClient((request) async {
        if (request.method == "GET") {
          return jsonResponse(invitationsJson, 200);
        }

        return http.Response("The team is full", 409);
      }),
    );
  });
}
