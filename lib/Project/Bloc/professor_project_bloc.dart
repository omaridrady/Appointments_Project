import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/Project/Data/course_service.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfessorProjectBloc
    extends Bloc<ProfessorProjectEvent, ProfessorProjectState> {
  ProfessorProjectBloc({required String uid})
    : super(const ProfessorProjectState()) {
    on<LoadProjectCourses>((event, emit) async {
      emit(state.copyWith(coursesStatus: enStatus.loading));
      try {
        final courses = await CourseService.getProfCourses(uid);
        emit(state.copyWith(coursesStatus: enStatus.success, courses: courses));
      } catch (e) {
        emit(
          state.copyWith(
            coursesStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<SelectProjectCourse>((event, emit) async {
      emit(
        state.copyWith(
          projectStatus: enStatus.loading,
          selectedCourse: () => event.course,
          project: () => null,
        ),
      );
      try {
        final project = await ProjectService.getProjectForCourse(
          event.course.courseId,
        );
        emit(
          state.copyWith(
            projectStatus: enStatus.success,
            project: () => project,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            projectStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddProject>((event, emit) async {
      emit(state.copyWith(addProjectStatus: enStatus.loading));
      try {
        final added = await ProjectService.addProject(
          event.project,
          event.courseId,
        );
        emit(
          state.copyWith(
            addProjectStatus: enStatus.success,
            project: () => added,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            addProjectStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<EditProject>((event, emit) async {
      emit(state.copyWith(editProjectStatus: enStatus.loading));
      try {
        final edited = await ProjectService.editProject(
          event.id,
          event.project,
        );
        emit(
          state.copyWith(
            editProjectStatus: enStatus.success,
            project: () => edited,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            editProjectStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddMilestone>((event, emit) async {
      emit(state.copyWith(addMilestoneStatus: enStatus.loading));
      try {
        final added = await ProjectService.addMilestone(
          event.milestone,
          event.projectId,
        );
        final list = [...state.project!.milestones, added];
        emit(
          state.copyWith(
            addMilestoneStatus: enStatus.success,
            project: () => state.project!.withMilestones(list),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            addMilestoneStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<EditMilestone>((event, emit) async {
      emit(state.copyWith(editMilestoneStatus: enStatus.loading));
      try {
        final edited = await ProjectService.editMilestone(
          event.id,
          event.milestone,
        );
        final list = state.project!.milestones
            .map((m) => m.id == edited.id ? edited : m)
            .toList();
        emit(
          state.copyWith(
            editMilestoneStatus: enStatus.success,
            project: () => state.project!.withMilestones(list),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            editMilestoneStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<DeleteMilestone>((event, emit) async {
      emit(state.copyWith(deleteMilestoneStatus: enStatus.loading));
      try {
        await ProjectService.deleteMilestone(event.id);
        final list = state.project!.milestones
            .where((m) => m.id != event.id)
            .toList();
        emit(
          state.copyWith(
            deleteMilestoneStatus: enStatus.success,
            project: () => state.project!.withMilestones(list),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            deleteMilestoneStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
