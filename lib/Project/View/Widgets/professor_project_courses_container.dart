import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_course_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The professor's courses in the Project tab.
class ProfessorProjectCoursesContainer extends StatelessWidget {
  const ProfessorProjectCoursesContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfessorProjectBloc, ProfessorProjectState>(
      builder: (context, state) {
        if (state.coursesStatus == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load courses",
            onRetry: () =>
                context.read<ProfessorProjectBloc>().add(LoadProjectCourses()),
          );
        }
        if (state.coursesStatus != enStatus.success && state.courses.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.courses.isEmpty) {
          return const EmptyView(
            icon: Icons.menu_book_outlined,
            message: "No courses found",
          );
        }

        return ProfessorCourseCard(
          courses: state.courses,
          selectedCourseId: state.selectedCourse?.courseId,
          onCourseSelected: state.isBusy
              ? null
              : (course) => context.read<ProfessorProjectBloc>().add(
                  SelectProjectCourse(course: course),
                ),
        );
      },
    );
  }
}
