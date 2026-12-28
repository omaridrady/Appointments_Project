import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/course_service.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/models/dto_create_project.dart';
import 'package:appointments_projects_app/models/dto_create_milestone.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/models/dto_milestone.dart';

class ProfessorProjectBloc
    extends Bloc<ProfessorProjectEvent, ProfessorProjectState> {
  ProfessorProjectBloc({required String uid})
    : super(const ProfessorProjectState()) {
    on<LoadProfessorProjectCourses>((event, emit) async {
      if (state.isBusy) return;

      emit(const ProfessorProjectState(coursesStatus: enStatus.loading));

      try {
        final courses = await CourseService.getProfCourses(uid);

        emit(state.copyWith(courses: courses, coursesStatus: enStatus.success));
      } catch (e) {
        emit(
          state.copyWith(
            coursesStatus: enStatus.failure,
            coursesError: () => _errorMessage(e),
          ),
        );
      }
    });

    on<SelectProjectCourse>((event, emit) async {
      if (state.isBusy || state.coursesStatus != enStatus.success) {
        return;
      }

      final matching = state.courses.where(
        (course) => course.courseId == event.courseId,
      );

      if (matching.isEmpty) return;

      emit(
        state.copyWith(
          selectedCourse: () => matching.first,
          project: () => null,
          projectStatus: enStatus.loading,
          actionStatus: enStatus.initial,
          projectError: () => null,
          actionError: () => null,
          actionMessage: () => null,
        ),
      );

      try {
        final project = await ProjectService.getProjectForCourse(
          event.courseId,
        );

        emit(
          state.copyWith(
            project: () => project,
            projectStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            projectStatus: enStatus.failure,
            projectError: () => _errorMessage(e),
          ),
        );
      }
    });

    on<SaveProjectSettings>((event, emit) async {
      final project = state.project;

      if (!state.canManage ||
          state.selectedCourse?.courseId != event.courseId ||
          project?.id != event.projectId) {
        return;
      }

      if (event.minSize < 1 ||
          event.maxSize < event.minSize ||
          event.maxSize > 32767) {
        _validationFailure(emit, "Enter a valid minimum and maximum team size");
        return;
      }

      final request = DtoCreateProject(
        minStudentNumber: event.minSize,
        maxStudentNumber: event.maxSize,
      );

      await _runAction(
        emit,
        action: () => project == null
            ? ProjectService.addProject(request, event.courseId)
            : ProjectService.editProject(project.id, request),
        message: project == null
            ? "Project created successfully"
            : "Project settings updated",
      );
    });

    on<SaveProjectMilestone>((event, emit) async {
      final project = state.project;

      if (!state.canManage ||
          project == null ||
          project.id != event.projectId) {
        return;
      }

      DtoMilestone? existing;

      if (event.milestoneId != null) {
        final matches = project.milestones.where(
          (item) => item.id == event.milestoneId,
        );

        if (matches.isEmpty) return;

        existing = matches.first;
      }

      final name = event.name.trim();
      final description = event.description.trim();

      if (name.isEmpty || description.isEmpty) {
        _validationFailure(emit, "Phase title and description are required");
        return;
      }

      final deadlineChanged =
          existing == null ||
          !existing.deadLine.isAtSameMomentAs(event.deadLine);

      if (deadlineChanged && !event.deadLine.isAfter(DateTime.now())) {
        _validationFailure(emit, "The deadline must be in the future");
        return;
      }

      final request = DtoCreateMilestone(
        name: name,
        description: description,
        deadLine: event.deadLine,
      );

      final milestoneId = event.milestoneId;

      await _runAction(
        emit,
        action: () async {
          final milestone = milestoneId == null
              ? await ProjectService.addMilestone(request, project.id)
              : await ProjectService.editMilestone(milestoneId, request);

          final updated = [
            ...project.milestones.where((item) => item.id != milestone.id),
            milestone,
          ];

          return _withMilestones(project, updated);
        },
        message: milestoneId == null ? "Phase added" : "Phase updated",
      );
    });

    on<DeleteProjectMilestone>((event, emit) async {
      final project = state.project;

      if (!state.canManage ||
          project == null ||
          project.id != event.projectId ||
          !project.milestones.any((item) => item.id == event.milestoneId)) {
        return;
      }

      await _runAction(
        emit,
        action: () async {
          await ProjectService.deleteMilestone(event.milestoneId);

          final updated = project.milestones
              .where((item) => item.id != event.milestoneId)
              .toList();

          return _withMilestones(project, updated);
        },
        message: "Phase deleted",
      );
    });
  }

  void _validationFailure(Emitter<ProfessorProjectState> emit, String error) {
    emit(
      state.copyWith(
        actionStatus: enStatus.failure,
        actionError: () => error,
        actionMessage: () => null,
      ),
    );
  }

  Future<void> _runAction(
    Emitter<ProfessorProjectState> emit, {
    required Future<DtoProject> Function() action,
    required String message,
  }) async {
    emit(
      state.copyWith(
        actionStatus: enStatus.loading,
        actionError: () => null,
        actionMessage: () => null,
      ),
    );

    try {
      final project = await action();

      emit(
        state.copyWith(
          project: () => project,
          actionStatus: enStatus.success,
          actionMessage: () => message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          actionStatus: enStatus.failure,
          actionError: () => _errorMessage(e),
        ),
      );
    }
  }

  static DtoProject _withMilestones(
    DtoProject project,
    List<DtoMilestone> milestones,
  ) {
    final sorted = List<DtoMilestone>.of(milestones)
      ..sort((a, b) {
        final byDeadline = a.deadLine.compareTo(b.deadLine);
        return byDeadline != 0 ? byDeadline : a.id.compareTo(b.id);
      });

    return DtoProject(
      id: project.id,
      courseId: project.courseId,
      courseName: project.courseName,
      profName: project.profName,
      minStudentNumber: project.minStudentNumber,
      maxStudentNumber: project.maxStudentNumber,
      milestones: List<DtoMilestone>.unmodifiable(sorted),
    );
  }

  static String _errorMessage(Object error) {
    return error.toString().replaceFirst("Exception: ", "");
  }
}
