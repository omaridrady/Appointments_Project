import 'dart:async';
import 'dart:typed_data';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_event.dart';
import 'package:appointments_projects_app/Project/View/Screens/professor_team_project_screen.dart';
import 'package:appointments_projects_app/models/dto_create_submission.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'package:appointments_projects_app/models/dto_team_milestone.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

SubmissionAttachment file(String name, [int size = 3]) =>
    SubmissionAttachment(fileName: name, bytes: Uint8List(size));

void main() {
  const path = "/Submission/team/10/milestone/2/student/student-1";

  Future<SubmissionBloc> open() async {
    final bloc = SubmissionBloc(uid: "student-1");
    await dispatch(
      bloc,
      LoadTeamMilestones(teamId: 10),
      (s) => s.status == enStatus.success,
    );
    return bloc;
  }

  test("A milestone can have a null submission or description", () {
    final milestone = DtoTeamMilestone.fromJson({
      ...teamMilestoneJson(1),
      "description": null,
    });
    expect(milestone.submission, isNull);
    expect(milestone.description, "");
  });

  test("Submits the files and the description, then reloads", () async {
    final api = FakeApi()
      ..on("GET /Submission/team/10", [teamMilestoneJson(2)]);
    String sent = "";
    api.routes["POST $path"] = (request) {
      sent = request.body;
      return reply(submissionJson(), 201);
    };
    await api.run(() async {
      final state = await dispatch(
        await open(),
        AddSubmission(
          milestoneId: 2,
          submission: DtoCreateSubmission(
            description: "Our work",
            files: [file("report.pdf"), file("slides.pptx")],
          ),
        ),
        (s) => s.submitStatus == enStatus.success,
      );
      expect(state.milestones.single.submission!.id, 7);
      expect(state.milestones.single.status, MilestoneStatus.done);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    expect(sent, contains('name="description"'));
    expect('name="files"'.allMatches(sent).length, 2);
    expect(sent, contains('filename="report.pdf"'));
    expect(api.count("GET /Submission/team/10"), 2);
  });

  test("A rejected submission shows the API's reason", () async {
    final api = FakeApi()
      ..on("GET /Submission/team/10", [teamMilestoneJson(2)])
      ..on("POST $path", "The work can't be submitted", 409);
    await api.run(() async {
      final state = await dispatch(
        await open(),
        AddSubmission(
          milestoneId: 2,
          submission: DtoCreateSubmission(files: [file("a.pdf")]),
        ),
        (s) => s.submitStatus == enStatus.failure,
      );
      expect(state.errorMessage, "The work can't be submitted");
      expect(state.milestones.single.submission, isNull);
    });
  });

  test("The answer of the previous team is ignored", () async {
    final slow = Completer<void>();
    final api = FakeApi()
      ..on("GET /Submission/team/11", [teamMilestoneJson(5)]);
    api.routes["GET /Submission/team/10"] = (_) async {
      await slow.future;
      return reply([teamMilestoneJson(1)]);
    };
    await api.run(() async {
      final bloc = SubmissionBloc(uid: "student-1")
        ..add(LoadTeamMilestones(teamId: 10));
      await dispatch(
        bloc,
        LoadTeamMilestones(teamId: 11),
        (s) => s.status == enStatus.success,
      );
      slow.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.milestones.single.id, 5);
    });
  });

  test("Checks the type and the size of the files like the API", () {
    expect(file("report.PDF").validationError, isNull);
    expect(file("image.webp").validationError, contains("Unsupported"));
    expect(file("noextension").validationError, contains("Unsupported"));
    expect(
      file("big.pdf", SubmissionAttachment.maxSize + 1).validationError,
      contains("20 MB"),
    );
  });

  testWidgets("The professor comments but can't submit", (tester) async {
    final api = FakeApi()
      ..on("GET /Submission/team/10", [
        teamMilestoneJson(1, status: "done", submission: submissionJson()),
        teamMilestoneJson(2),
      ])
      ..on("PATCH /Submission/7/prof/prof-1/comment", "", 204);
    await api.run(() async {
      await pumpScreen(
        tester,
        const ProfessorTeamProjectScreen(
          team: DtoProfTeam(
            id: 10,
            name: "Code Builders",
            members: [],
            hasLateMilestone: false,
            hasSizeProblem: false,
          ),
          courseName: "Mobile Development",
        ),
        userId: "prof-1",
        userType: enUserType.professor,
      );
      expect(find.text("Submit phase"), findsNothing);
      await tap(tester, find.text("Add comment"));
      await tester.enterText(find.byType(TextFormField), "  Good work ");
      await tester.pump();
      await tap(tester, find.text("Send"));
      expect(find.text("Good work"), findsOneWidget);
      expect(find.text("Edit comment"), findsOneWidget);
      expect(find.text("Comment saved"), findsOneWidget);
    });
  });

  testWidgets("Retry works after the phases fail to load", (tester) async {
    final api = FakeApi();
    await api.run(() async {
      await pumpScreen(
        tester,
        const ProfessorTeamProjectScreen(
          team: DtoProfTeam(
            id: 10,
            name: "T",
            members: [],
            hasLateMilestone: false,
            hasSizeProblem: false,
          ),
          courseName: "C",
        ),
        userId: "prof-1",
        userType: enUserType.professor,
      );
      api.on("GET /Submission/team/10", [teamMilestoneJson(1)]);
      await tap(tester, find.text("Retry"));
      expect(find.text("Phase 1"), findsOneWidget);
    });
  });
}
