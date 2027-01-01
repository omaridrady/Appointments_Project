import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_state.dart';
import 'package:appointments_projects_app/Project/Data/submission_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubmissionBloc extends Bloc<SubmissionEvent, SubmissionState> {
  SubmissionBloc({required String uid}) : super(const SubmissionState()) {
    on<LoadTeamMilestones>((event, emit) async {
      // Another team: don't show the milestones of the previous one.
      if (event.teamId != state.teamId) {
        emit(state.copyWith(teamId: () => event.teamId, milestones: const []));
      }
      emit(state.copyWith(status: enStatus.loading));
      try {
        final milestones = await SubmissionService.getTeamMilestones(
          event.teamId,
        );
        // The user opened another team while this one was loading.
        if (event.teamId != state.teamId) return;
        emit(state.copyWith(status: enStatus.success, milestones: milestones));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddSubmission>((event, emit) async {
      emit(state.copyWith(submitStatus: enStatus.loading));
      try {
        final teamId = state.teamId!;
        final added = await SubmissionService.addSubmission(
          event.submission,
          teamId,
          event.milestoneId,
          uid,
        );
        final list = state.milestones
            .map((m) => m.id == event.milestoneId ? m.withSubmission(added) : m)
            .toList();
        emit(state.copyWith(submitStatus: enStatus.success, milestones: list));
        // The next milestone is the current one now, the API knows which.
        if (teamId == state.teamId) add(LoadTeamMilestones(teamId: teamId));
      } catch (e) {
        emit(
          state.copyWith(
            submitStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddComment>((event, emit) async {
      emit(state.copyWith(commentStatus: enStatus.loading));
      try {
        await SubmissionService.addComment(
          event.submissionId,
          uid,
          event.comment,
        );
        final list = state.milestones
            .map(
              (m) => m.submission?.id == event.submissionId
                  ? m.withSubmission(m.submission!.withComment(event.comment))
                  : m,
            )
            .toList();
        emit(state.copyWith(commentStatus: enStatus.success, milestones: list));
      } catch (e) {
        emit(
          state.copyWith(
            commentStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<DownloadFile>((event, emit) async {
      emit(state.copyWith(downloadStatus: enStatus.loading));
      try {
        final bytes = await SubmissionService.getFile(event.file.id, uid);
        // The user chooses where to save it; null means they cancelled.
        final saved = await FilePicker.saveFile(
          fileName: event.file.fileName.split(RegExp(r'[/\\]')).last,
          bytes: bytes,
        );
        emit(
          state.copyWith(
            downloadStatus: saved == null ? enStatus.initial : enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            downloadStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
