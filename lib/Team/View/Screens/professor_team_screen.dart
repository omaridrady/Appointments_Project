import 'package:appointments_projects_app/Team/Data/team_redistribution_repository.dart';
import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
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
  final TeamSubmissionRepository? submissionRepository;
  final TeamRedistributionRepository? redistributionRepository;

  const ProfessorTeamScreen({
    super.key,
    required this.userId,
    this.submissionRepository,
    this.redistributionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfessorTeamBloc(
        uid: userId,
        redistributionRepository: redistributionRepository,
      )..add(LoadProfessorCourses()),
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
              final colors = theme.colorScheme;
              final shape = RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              );

              Widget empty(String label, IconData icon) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 36,
                      color: colors.onSurfaceVariant.withValues(alpha: 0.65),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 14,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );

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
                  ProfessorCourseCard(
                    courses: state.courses,
                    selectedCourseId: course?.courseId,
                    collapseSelected: true,
                    selectedSubtitle: project == null
                        ? null
                        : "${project.minStudentNumber}–${project.maxStudentNumber} members per team",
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
                      empty("No project yet", Icons.folder_open_outlined)
                    else ...[
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          shape: shape,
                        ),
                        icon: const Icon(Icons.shuffle),
                        label: const Text("Assign remaining students"),
                        onPressed: state.canAssign
                            ? () async {
                                final size = await showRandomAssignmentDialog(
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

                      if (redistributionRepository != null) ...[
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: shape,
                            foregroundColor: colors.error,
                            side: BorderSide(color: colors.error),
                          ),
                          icon: const Icon(Icons.groups_outlined),
                          label: const Text("Redistribute all students"),
                          onPressed: state.canAssign
                              ? () async {
                                  final size = await showRandomAssignmentDialog(
                                    context,
                                    minSize: project.minStudentNumber,
                                    maxSize: project.maxStudentNumber,
                                    redistributeAll: true,
                                  );

                                  if (size == null || !context.mounted) {
                                    return;
                                  }

                                  bloc.add(
                                    RedistributeAllStudents(
                                      courseId: course.courseId,
                                      teamSize: size,
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ],

                      if (state.assignmentStatus == enStatus.loading)
                        const LinearProgressIndicator(),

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
                            if (state.teams.isNotEmpty)
                              Text(
                                "${state.teams.length} ${state.teams.length == 1 ? 'team' : 'teams'}",
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      if (state.teams.isEmpty)
                        empty("No teams yet", Icons.groups_outlined),

                      for (final team in state.teams)
                        ProfessorTeamCard(
                          team: team,
                          minSize: project.minStudentNumber,
                          maxSize: project.maxStudentNumber,
                          onOpen: state.isBusy
                              ? null
                              : () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ProfessorTeamProjectScreen(
                                            team: team,
                                            project: project,
                                            userId: userId,
                                            submissionRepository:
                                                submissionRepository,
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
