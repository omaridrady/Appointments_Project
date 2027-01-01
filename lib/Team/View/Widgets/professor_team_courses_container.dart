import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_course_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The professor's courses in the Team tab.
class ProfessorTeamCoursesContainer extends StatelessWidget {
  const ProfessorTeamCoursesContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfessorTeamBloc, ProfessorTeamState>(
      builder: (context, state) {
        if (state.coursesStatus == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load courses",
            onRetry: () =>
                context.read<ProfessorTeamBloc>().add(LoadProfessorCourses()),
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

        final project = state.project;
        final isBusy =
            state.teamsStatus == enStatus.loading ||
            state.assignStatus == enStatus.loading;

        return ProfessorCourseCard(
          courses: state.courses,
          selectedCourseId: state.selectedCourse?.courseId,
          selectedSubtitle: project == null
              ? null
              : "${project.minStudentNumber}–${project.maxStudentNumber} members per team",
          onCourseSelected: isBusy
              ? null
              : (course) => context.read<ProfessorTeamBloc>().add(
                  SelectProfessorCourse(course: course),
                ),
        );
      },
    );
  }
}
