import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:appointments_projects_app/Project/Data/submission_multipart.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_submission_panel.dart';

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_state.dart';
import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
import 'package:appointments_projects_app/models/dto_create_submission.dart';
import 'package:appointments_projects_app/models/dto_team_milestone.dart';
import 'package:appointments_projects_app/models/dto_submission.dart';
import 'package:appointments_projects_app/models/dto_related_file.dart';

DtoTeamMilestone phase(List<DtoSubmission> submissions) {
  return DtoTeamMilestone(
    id: 1,
    name: "Design",
    description: "Prepare the design",
    deadLine: DateTime(2030),
    status: MilestoneStatus.current,
    submissions: submissions,
  );
}

class FakeRepository implements TeamSubmissionRepository {
  int loads = 0;
  int submits = 0;
  int comments = 0;

  bool failLoad = false;
  bool failSubmit = false;

  List<DtoTeamMilestone> data = [
    phase([
      DtoSubmission(
        id: 10,
        description: "Initial design",
        createdAt: DateTime(2026),
      ),
    ]),
  ];

  @override
  Future<List<DtoTeamMilestone>> getTeamMilestones({
    required int teamId,
    required String userId,
  }) async {
    loads++;
    if (failLoad) throw Exception("Unable to load phases");
    return List.of(data);
  }

  @override
  Future<DtoSubmission> submit({
    required int teamId,
    required int milestoneId,
    required String studentId,
    required DtoCreateSubmission submission,
  }) async {
    submits++;

    if (failSubmit) {
      throw Exception("Upload failed");
    }

    final result = DtoSubmission(
      id: 11,
      description: submission.description,
      createdAt: DateTime(2026),
      files: [DtoRelatedFile(id: 1, fileName: submission.files.first.fileName)],
    );

    data = [
      phase([...data.first.submissions, result]),
    ];

    return result;
  }

  @override
  Future<DtoSubmission> comment({
    required int submissionId,
    required String profId,
    required String comment,
  }) async {
    comments++;

    final previous = data.first.submissions.first;

    final result = DtoSubmission(
      id: previous.id,
      description: previous.description,
      createdAt: previous.createdAt,
      files: previous.files,
      profComment: comment,
    );

    data = [
      phase([result]),
    ];

    return result;
  }

  @override
  Future<Uint8List> downloadFile({
    required int fileId,
    required String userId,
  }) async {
    return Uint8List.fromList([1, 2, 3]);
  }
}

Future<TeamSubmissionState> dispatch(
  TeamSubmissionBloc bloc,
  TeamSubmissionEvent event,
  bool Function(TeamSubmissionState) completed,
) {
  final result = bloc.stream
      .firstWhere(completed)
      .timeout(const Duration(seconds: 3));

  bloc.add(event);
  return result;
}

void main() {
  late FakeRepository repository;

  setUp(() {
    repository = FakeRepository();
  });

  TeamSubmissionBloc createBloc({bool professor = false}) {
    final bloc = TeamSubmissionBloc(
      repository: repository,
      teamId: 1,
      userId: professor ? "prof-1" : "student-1",
      isProfessor: professor,
    );

    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> load(TeamSubmissionBloc bloc) async {
    await dispatch(
      bloc,
      const LoadTeamMilestones(),
      (state) => state.status == enStatus.success,
    );
  }

  DtoCreateSubmission validSubmission() {
    return DtoCreateSubmission(
      description: "Design document",
      files: [
        SubmissionAttachment(
          fileName: "design.pdf",
          size: 3,
          bytes: Uint8List.fromList([1, 2, 3]),
        ),
      ],
    );
  }

  test("loads team milestones", () async {
    final bloc = createBloc();
    await load(bloc);

    expect(bloc.state.milestones.single.name, "Design");
    expect(repository.loads, 1);
  });

  test("handles milestone loading failure", () async {
    final bloc = createBloc();
    repository.failLoad = true;

    final state = await dispatch(
      bloc,
      const LoadTeamMilestones(),
      (state) => state.status == enStatus.failure,
    );

    expect(state.errorMessage, "Unable to load phases");
  });

  test("student submits and receives refreshed data", () async {
    final bloc = createBloc();
    await load(bloc);

    final state = await dispatch(
      bloc,
      SubmitTeamMilestone(milestoneId: 1, submission: validSubmission()),
      (state) => state.actionStatus == enStatus.success,
    );

    expect(repository.submits, 1);
    expect(repository.loads, 2);
    expect(state.milestones.single.submissions.length, 2);
    expect(
      state.milestones.single.submissions.last.files.single.fileName,
      "design.pdf",
    );
  });

  test("invalid submission is rejected before repository call", () async {
    final bloc = createBloc();
    await load(bloc);

    final state = await dispatch(
      bloc,
      const SubmitTeamMilestone(
        milestoneId: 1,
        submission: DtoCreateSubmission(files: []),
      ),
      (state) => state.actionStatus == enStatus.failure,
    );

    expect(repository.submits, 0);
    expect(state.actionErrorMessage, "Attach at least one file");
  });

  test("professor cannot submit student files", () async {
    final bloc = createBloc(professor: true);
    await load(bloc);

    await dispatch(
      bloc,
      SubmitTeamMilestone(milestoneId: 1, submission: validSubmission()),
      (state) => state.actionStatus == enStatus.failure,
    );

    expect(repository.submits, 0);
  });

  test("professor saves a trimmed comment", () async {
    final bloc = createBloc(professor: true);
    await load(bloc);

    final state = await dispatch(
      bloc,
      const SendProfessorComment(submissionId: 10, comment: "  Good work  "),
      (state) => state.actionStatus == enStatus.success,
    );

    expect(repository.comments, 1);
    expect(state.milestones.single.submissions.single.profComment, "Good work");
  });

  test("student cannot add professor comments", () async {
    final bloc = createBloc();
    await load(bloc);

    await dispatch(
      bloc,
      const SendProfessorComment(submissionId: 10, comment: "Comment"),
      (state) => state.actionStatus == enStatus.failure,
    );

    expect(repository.comments, 0);
  });

  test("failed upload preserves existing milestones", () async {
    final bloc = createBloc();
    await load(bloc);
    repository.failSubmit = true;

    final state = await dispatch(
      bloc,
      SubmitTeamMilestone(milestoneId: 1, submission: validSubmission()),
      (state) => state.actionStatus == enStatus.failure,
    );

    expect(state.actionErrorMessage, "Upload failed");
    expect(state.milestones.single.submissions.length, 1);
    expect(state.status, enStatus.success);
  });

  test(
    "successful upload is not reported as failed when refresh fails",
    () async {
      final bloc = createBloc();
      await load(bloc);
      repository.failLoad = true;

      final state = await dispatch(
        bloc,
        SubmitTeamMilestone(milestoneId: 1, submission: validSubmission()),
        (state) => state.actionStatus == enStatus.success,
      );

      expect(repository.submits, 1);
      expect(state.status, enStatus.failure);
      expect(state.actionMessage, contains("Please refresh"));
    },
  );

  test("multipart sends files and description", () async {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse("https://example.invalid"),
    );

    await SubmissionMultipart.addToRequest(request, validSubmission());

    expect(request.fields["description"], "Design document");
    expect(request.files.single.field, "files");
    expect(request.files.single.filename, "design.pdf");
    expect(request.files.single.length, 3);
  });

  test("multipart omits blank description", () async {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse("https://example.invalid"),
    );

    await SubmissionMultipart.addToRequest(
      request,
      DtoCreateSubmission(description: "   ", files: validSubmission().files),
    );

    expect(request.fields.containsKey("description"), isFalse);
    expect(request.files.length, 1);
  });

  test("unsupported file extensions are rejected", () {
    final attachment = SubmissionAttachment(
      fileName: "program.exe",
      size: 3,
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    expect(attachment.validationError, contains("Unsupported file type"));
  });

  test("files larger than 20 MB are rejected", () {
    final attachment = SubmissionAttachment(
      fileName: "design.pdf",
      size: SubmissionAttachment.maxSize + 1,
      bytes: Uint8List(1),
    );

    expect(attachment.validationError, contains("20 MB"));
  });

  Widget submissionScreen({bool professor = false}) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: TeamSubmissionPanel(
            repository: repository,
            teamId: 1,
            userId: professor ? "prof-1" : "student-1",
            isProfessor: professor,
          ),
        ),
      ),
    );
  }

  testWidgets("student sees submission action but not comment action", (
    tester,
  ) async {
    await tester.pumpWidget(submissionScreen());
    await tester.pumpAndSettle();

    expect(find.text("Submit phase"), findsOneWidget);
    expect(find.text("Add comment"), findsNothing);
  });

  testWidgets("professor sees comment action but not submission action", (
    tester,
  ) async {
    await tester.pumpWidget(submissionScreen(professor: true));
    await tester.pumpAndSettle();

    expect(find.text("Add comment"), findsOneWidget);
    expect(find.text("Submit phase"), findsNothing);
  });

  testWidgets("retry recovers from phase loading failure", (tester) async {
    repository.failLoad = true;

    await tester.pumpWidget(submissionScreen());
    await tester.pumpAndSettle();

    expect(find.text("Unable to load phases"), findsOneWidget);

    repository.failLoad = false;

    await tester.tap(find.text("Retry"));
    await tester.pumpAndSettle();

    expect(find.text("Design"), findsOneWidget);
    expect(find.text("Unable to load phases"), findsNothing);
  });
}
