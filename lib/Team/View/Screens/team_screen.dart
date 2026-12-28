import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/build_team_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/course_card.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TeamScreen extends StatelessWidget {
  final String userId;
  final enUserType userType;

  const TeamScreen({super.key, required this.userId, required this.userType});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    if (userType != enUserType.student) {
      return Scaffold(
        appBar: AppBar(title: const Text("Teams")),
        body: Center(
          child: Text(
            userType == enUserType.guest
                ? "Teams are not available for guests"
                : "Course teams are not available yet",
          ),
        ),
      );
    }

    return BlocProvider(
      create: (context) => TeamBloc(uid: userId)..add(LoadProjects()),
      child: Scaffold(
        appBar: AppBar(title: const Text("Teams")),
        body: SafeArea(
          top: false,
          child: BlocConsumer<TeamBloc, TeamState>(
            listenWhen: (previous, current) =>
                previous.requestActionStatus != current.requestActionStatus,
            listener: (context, state) {
              if (state.requestActionStatus == enStatus.failure) {
                AppSnackBar.error(
                  context,
                  state.requestErrorMessage ?? "Something went wrong",
                );
              }

              if (state.requestActionStatus == enStatus.success) {
                AppSnackBar.success(
                  context,
                  state.teamRequest == null
                      ? "Request deleted"
                      : "Request posted",
                );
              }
            },
            builder: (context, state) {
              if (state.status == enStatus.initial ||
                  state.status == enStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == enStatus.failure) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? "Failed to load courses"),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          context.read<TeamBloc>().add(LoadProjects());
                        },
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                );
              }

              if (state.projects.isEmpty) {
                return const Center(child: Text("No courses found"));
              }

              final project = state.selectedProject;
              final request = state.teamRequest;

              final busy =
                  state.requestStatus == enStatus.loading ||
                  state.requestActionStatus == enStatus.loading;

              return ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Text(
                    state.projects.every((p) => p.teamId == null)
                        ? "You don't have a team yet. Choose the course first, then build your team for it."
                        : "Choose your course to view or manage your team.",
                    style: text.bodySmall,
                  ),

                  const SizedBox(height: 8),

                  CourseCard(
                    courses: state.projects,
                    selectedProjectId: project?.projectId,
                    onCourseSelected: busy
                        ? null
                        : (project) {
                            context.read<TeamBloc>().add(
                              SelectProject(project: project),
                            );
                          },
                  ),

                  const SizedBox(height: 12),

                  BuildTeamCard(
                    selectedProject: project,
                    teamRequest: request,
                    requestStatus: state.requestStatus,
                    requestActionStatus: state.requestActionStatus,
                    errorMessage: state.requestErrorMessage,
                    onPostSkills: project == null
                        ? null
                        : (message) {
                            context.read<TeamBloc>().add(
                              AddTeamRequest(
                                courseId: project.courseId,
                                message: message,
                              ),
                            );
                          },
                    onDeleteRequest: request == null
                        ? null
                        : () {
                            context.read<TeamBloc>().add(
                              DeleteTeamRequest(id: request.id),
                            );
                          },
                    onRetry: project == null
                        ? null
                        : () {
                            context.read<TeamBloc>().add(
                              SelectProject(project: project),
                            );
                          },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
