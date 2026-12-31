import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_state.dart';

class TeamSubmissionBloc
    extends Bloc<TeamSubmissionEvent, TeamSubmissionState> {
  final TeamSubmissionRepository repository;
  final int teamId;
  final String userId;
  final bool isProfessor;

  TeamSubmissionBloc({
    required this.repository,
    required this.teamId,
    required this.userId,
    required this.isProfessor,
  }) : super(const TeamSubmissionState()) {
    on<LoadTeamMilestones>(_load);
    on<SubmitTeamMilestone>(_submit);
    on<SendProfessorComment>(_comment);
  }

  String _error(Object error) {
    return error.toString().replaceFirst("Exception: ", "");
  }

  Future<void> _load(
    LoadTeamMilestones event,
    Emitter<TeamSubmissionState> emit,
  ) async {
    if (state.isBusy) return;

    emit(
      state.copyWith(status: enStatus.loading, actionStatus: enStatus.initial),
    );

    try {
      final milestones = await repository.getTeamMilestones(
        teamId: teamId,
        userId: userId,
      );

      emit(
        state.copyWith(
          status: enStatus.success,
          milestones: List.unmodifiable(milestones),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(status: enStatus.failure, errorMessage: _error(error)),
      );
    }
  }

  void _reject(Emitter<TeamSubmissionState> emit, String message) {
    emit(
      state.copyWith(
        actionStatus: enStatus.failure,
        actionErrorMessage: message,
      ),
    );
  }

  Future<void> _submit(
    SubmitTeamMilestone event,
    Emitter<TeamSubmissionState> emit,
  ) async {
    if (state.isBusy || state.status != enStatus.success) return;

    if (isProfessor) {
      _reject(emit, "Only students can submit files");
      return;
    }

    if (!state.milestones.any(
      (milestone) => milestone.id == event.milestoneId,
    )) {
      _reject(emit, "Phase not found");
      return;
    }

    final error = event.submission.validationError;

    if (error != null) {
      _reject(emit, error);
      return;
    }

    await _runAction(emit, () async {
      await repository.submit(
        teamId: teamId,
        milestoneId: event.milestoneId,
        studentId: userId,
        submission: event.submission,
      );
    }, "Phase submitted successfully");
  }

  Future<void> _comment(
    SendProfessorComment event,
    Emitter<TeamSubmissionState> emit,
  ) async {
    if (state.isBusy || state.status != enStatus.success) return;

    if (!isProfessor) {
      _reject(emit, "Only professors can add comments");
      return;
    }

    final exists = state.milestones.any(
      (milestone) => milestone.submissions.any(
        (submission) => submission.id == event.submissionId,
      ),
    );

    if (!exists) {
      _reject(emit, "Submission not found");
      return;
    }

    final comment = event.comment.trim();

    if (comment.isEmpty) {
      _reject(emit, "Comment cannot be empty");
      return;
    }

    await _runAction(emit, () async {
      await repository.comment(
        submissionId: event.submissionId,
        profId: userId,
        comment: comment,
      );
    }, "Comment saved successfully");
  }

  Future<void> _runAction(
    Emitter<TeamSubmissionState> emit,
    Future<void> Function() action,
    String successMessage,
  ) async {
    emit(state.copyWith(actionStatus: enStatus.loading));

    try {
      await action();
    } catch (error) {
      emit(
        state.copyWith(
          actionStatus: enStatus.failure,
          actionErrorMessage: _error(error),
        ),
      );
      return;
    }

    try {
      final milestones = await repository.getTeamMilestones(
        teamId: teamId,
        userId: userId,
      );

      emit(
        state.copyWith(
          status: enStatus.success,
          actionStatus: enStatus.success,
          milestones: List.unmodifiable(milestones),
          actionMessage: successMessage,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: enStatus.failure,
          actionStatus: enStatus.success,
          actionMessage: "$successMessage. Please refresh the phases.",
          errorMessage: _error(error),
        ),
      );
    }
  }
}
