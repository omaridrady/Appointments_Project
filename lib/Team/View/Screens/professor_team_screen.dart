import 'package:appointments_projects_app/Project/View/Screens/professor_team_project_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_course_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_team_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/random_assignment_dialog.dart';

class ProfessorTeamScreen extends StatelessWidget {
  final String userId;

  const ProfessorTeamScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfessorTeamBloc(uid: userId)..add(LoadProfessorCourses()),
      child: Scaffold(
        appBar: AppBar(title: const Text("Teams")),
        body: SafeArea(
          top: false,
          child: BlocConsumer<ProfessorTeamBloc, ProfessorTeamState>(
            listenWhen: (previous, current) =>
                previous.assignmentStatus != current.assignmentStatus,

            listener: (context, state) {
              if (state.assignmentStatus == enStatus.failure) {
                AppSnackBar.error(
                  context,
                  state.assignmentError ?? "Assignment failed",
                );
              }

              if (state.assignmentStatus == enStatus.success) {
                AppSnackBar.success(context, "Team list updated");
              }
            },

            builder: (context, state) {
              final bloc = context.read<ProfessorTeamBloc>();
              final theme = Theme.of(context);

              if (state.coursesStatus == enStatus.initial ||
                  state.coursesStatus == enStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.coursesStatus == enStatus.failure) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.coursesError ?? "Failed to load courses"),
                      TextButton(
                        onPressed: () => bloc.add(LoadProfessorCourses()),
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                );
              }

              if (state.courses.isEmpty) {
                return const Center(child: Text("No courses found"));
              }

              final course = state.selectedCourse;
              final project = state.project;

              return ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Text(
                    "Choose your course to manage its teams.",
                    style: theme.textTheme.bodySmall,
                  ),

                  const SizedBox(height: 8),

                  ProfessorCourseCard(
                    courses: state.courses,
                    selectedCourseId: course?.courseId,
                    onCourseSelected: state.isBusy
                        ? null
                        : (id) {
                            bloc.add(SelectProfessorCourse(courseId: id));
                          },
                  ),

                  if (course != null) ...[
                    const SizedBox(height: 12),

                    if (state.courseStatus == enStatus.loading)
                      const Center(child: CircularProgressIndicator())
                    else if (state.courseStatus == enStatus.failure)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                state.courseError ??
                                    "Failed to load course teams",
                              ),
                              TextButton(
                                onPressed: () {
                                  bloc.add(
                                    SelectProfessorCourse(
                                      courseId: course.courseId,
                                    ),
                                  );
                                },
                                child: const Text("Retry"),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (project == null)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            "No project has been defined for this course.",
                          ),
                        ),
                      )
                    else ...[
                      Card(
                        color: theme.colorScheme.surfaceContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "Team size",
                                style: theme.textTheme.titleMedium,
                              ),

                              const SizedBox(height: 6),

                              Text(
                                "${project.minStudentNumber}–"
                                "${project.maxStudentNumber} students per team",
                                style: theme.textTheme.bodySmall,
                              ),

                              const SizedBox(height: 12),

                              OutlinedButton.icon(
                                icon: const Icon(Icons.shuffle),
                                label: const Text("Assign remaining students"),
                                onPressed: state.canAssign
                                    ? () async {
                                        final size =
                                            await showRandomAssignmentDialog(
                                              context,
                                              minSize: project.minStudentNumber,
                                              maxSize: project.maxStudentNumber,
                                            );

                                        if (size == null || !context.mounted) {
                                          return;
                                        }

                                        bloc.add(
                                          AssignRemainingStudents(
                                            courseId: course.courseId,
                                            teamSize: size,
                                          ),
                                        );
                                      }
                                    : null,
                              ),

                              if (state.assignmentStatus == enStatus.loading)
                                const LinearProgressIndicator(),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Course teams",
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              "${state.teams.length} teams",
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      if (state.teams.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text("No teams yet"),
                          ),
                        ),

                      for (final team in state.teams)
                        ProfessorTeamCard(
                          team: team,
                          onOpen: state.isBusy
                              ? null
                              : () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ProfessorTeamProjectScreen(
                                            team: team,
                                            project: project,
                                          ),
                                    ),
                                  );
                                },
                        ),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
