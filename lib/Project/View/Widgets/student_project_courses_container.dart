import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/course_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The student's courses in the Project tab.
class StudentProjectCoursesContainer extends StatelessWidget {
  const StudentProjectCoursesContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentProjectBloc, StudentProjectState>(
      builder: (context, state) {
        if (state.projectsStatus == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load projects",
            onRetry: () =>
                context.read<StudentProjectBloc>().add(LoadStudentProjects()),
          );
        }
        if (state.projectsStatus != enStatus.success &&
            state.projects.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.projects.isEmpty) {
          return const EmptyView(
            icon: Icons.menu_book_outlined,
            message: "No course projects found",
          );
        }

        return CourseCard(
          courses: state.projects,
          selectedProjectId: state.selectedProject?.projectId,
          collapseSelected: true,
          showTeamSizeInSelected: false,
          onCourseSelected: state.teamStatus == enStatus.loading
              ? null
              : (project) => context.read<StudentProjectBloc>().add(
                  SelectStudentProject(project: project),
                ),
        );
      },
    );
  }
}
