import 'package:appointments_projects_app/Helpers/app_settings.dart';
import 'package:appointments_projects_app/Team/View/Widgets/team_notifications_button.dart';
import 'package:appointments_projects_app/Team/Data/team_notification_repository.dart';
import 'package:appointments_projects_app/Team/Data/team_redistribution_repository.dart';
import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
import 'package:appointments_projects_app/Team/View/Screens/professor_team_screen.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/View/Screens/member_search_screen.dart';
import 'package:appointments_projects_app/Team/View/Screens/received_invitations_screen.dart';
import 'package:appointments_projects_app/Team/View/Widgets/build_team_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/course_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/my_team_card.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class TeamScreen extends StatelessWidget {
  final String userId;
  final TeamNotificationRepository? notificationRepository;
  final TeamSubmissionRepository? submissionRepository;
  final TeamRedistributionRepository? redistributionRepository;
  final enUserType userType;

  const TeamScreen({
    super.key,
    required this.userId,
    required this.userType,
    this.submissionRepository,
    this.redistributionRepository,
    this.notificationRepository,
  });

  @override
  Widget build(BuildContext context) {
    if (userType == enUserType.professor) {
      return ProfessorTeamScreen(
        userId: userId,
        submissionRepository: submissionRepository,
        redistributionRepository: redistributionRepository,
      );
    }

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

    return MultiBlocProvider(
      key: ValueKey(userId),
      providers: [
        BlocProvider<TeamBloc>(
          create: (_) => TeamBloc(uid: userId)..add(LoadProjects()),
        ),
        BlocProvider<ReceivedInvitationsBloc>(
          create: (_) =>
              ReceivedInvitationsBloc(uid: userId)
                ..add(LoadReceivedInvitations()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<TeamBloc, TeamState>(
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
          ),

          BlocListener<TeamBloc, TeamState>(
            listenWhen: (previous, current) =>
                previous.teamActionStatus != current.teamActionStatus,

            listener: (context, state) {
              if (state.teamActionStatus == enStatus.failure) {
                AppSnackBar.error(
                  context,
                  state.teamErrorMessage ?? "Team operation failed",
                );
              }

              if (state.teamActionStatus == enStatus.success) {
                AppSnackBar.success(
                  context,
                  state.teamActionMessage ?? "Team created successfully",
                );
              }
            },
          ),
        ],

        child: Scaffold(
          appBar: AppBar(
            title: const Text("Teams"),

            actions: [
              if (notificationRepository != null)
                TeamNotificationsButton(
                  repository: notificationRepository!,
                  userId: userId,
                ),

              BlocBuilder<TeamBloc, TeamState>(
                builder: (context, state) {
                  return TextButton.icon(
                    onPressed: state.isBusy || state.status == enStatus.loading
                        ? null
                        : () async {
                            final invitationsBloc = context
                                .read<ReceivedInvitationsBloc>();

                            invitationsBloc.add(LoadReceivedInvitations());

                            final team = await Navigator.of(context)
                                .push<DtoTeam>(
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider.value(
                                      value: invitationsBloc,
                                      child: const ReceivedInvitationsScreen(),
                                    ),
                                  ),
                                );

                            if (!context.mounted) return;

                            if (!invitationsBloc.isClosed) {
                              invitationsBloc.add(LoadReceivedInvitations());
                            }

                            if (team == null) return;

                            context.read<TeamBloc>().add(
                              LoadProjects(selectProjectId: team.projectId),
                            );

                            AppSnackBar.success(context, "You joined the team");
                          },

                    icon:
                        BlocBuilder<
                          ReceivedInvitationsBloc,
                          ReceivedInvitationsState
                        >(
                          builder: (context, invitationState) {
                            return ListenableBuilder(
                              listenable: AppSettings.instance,
                              builder: (context, _) => Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const Icon(Icons.mail_outline),
                                  if (invitationState.invitations.isNotEmpty &&
                                      AppSettings.instance.notificationsEnabled)
                                    const Positioned(
                                      top: -3,
                                      right: -3,
                                      child: TeamNotificationDot(),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),

                    label: const Text("Invitations"),
                  );
                },
              ),
            ],
          ),

          body: SafeArea(
            top: false,

            child: BlocBuilder<TeamBloc, TeamState>(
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
                final team = state.team;
                final profId = project?.profId;

                return ListView(
                  padding: const EdgeInsets.only(bottom: 16),

                  children: [
                    CourseCard(
                      courses: state.projects,
                      selectedProjectId: project?.projectId,
                      teamLayout: true,
                      collapseSelected: project?.teamId != null,

                      onCourseSelected: state.isBusy
                          ? null
                          : (project) {
                              context.read<TeamBloc>().add(
                                SelectProject(project: project),
                              );
                            },
                    ),

                    if (project != null && project.teamId == null)
                      const Divider(height: 24)
                    else
                      const SizedBox(height: 12),

                    if (project != null && project.teamId != null) ...[
                      if (state.teamStatus == enStatus.loading)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (state.teamStatus == enStatus.failure)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),

                            child: Column(
                              children: [
                                Text(
                                  state.teamErrorMessage ??
                                      "Failed to load team",
                                ),

                                const SizedBox(height: 8),

                                TextButton(
                                  onPressed: () {
                                    context.read<TeamBloc>().add(
                                      SelectProject(project: project),
                                    );
                                  },
                                  child: const Text("Retry"),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (team != null)
                        MyTeamCard(
                          team: team,
                          userId: userId,
                          isBusy: state.isBusy,

                          onLeaveTeam: () {
                            context.read<TeamBloc>().add(
                              LeaveTeam(teamId: team.id),
                            );
                          },

                          onRemoveMember: (member) {
                            context.read<TeamBloc>().add(
                              RemoveTeamMember(
                                teamId: team.id,
                                studentId: member.studentId,
                              ),
                            );
                          },

                          onChangeLeader: (member) {
                            context.read<TeamBloc>().add(
                              ChangeTeamLeader(
                                teamId: team.id,
                                newLeaderId: member.studentId,
                              ),
                            );
                          },

                          onFindMember:
                              profId != null &&
                                  profId.trim().isNotEmpty &&
                                  team.leaderId == userId &&
                                  team.members.length < team.maxStudentNumber
                              ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => MemberSearchScreen(
                                        courseId: project.courseId,
                                        profId: profId,
                                        team: team,
                                        userId: userId,
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                    ] else
                      BuildTeamCard(
                        selectedProject: project,
                        teamRequest: request,
                        requestStatus: state.requestStatus,
                        requestActionStatus: state.requestActionStatus,
                        teamActionStatus: state.teamActionStatus,
                        errorMessage: state.requestErrorMessage,

                        onCreateTeam: project == null
                            ? null
                            : (name) {
                                context.read<TeamBloc>().add(
                                  AddTeam(
                                    projectId: project.projectId,
                                    name: name,
                                  ),
                                );
                              },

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

                        onRetry: project == null || state.isBusy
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
      ),
    );
  }
}
