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
  final enUserType userType;

  const TeamScreen({super.key, required this.userId, required this.userType});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    if (userType == enUserType.professor) {
      return ProfessorTeamScreen(userId: userId);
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

                            if (team == null || !context.mounted) {
                              return;
                            }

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
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const Icon(Icons.mail_outline),

                                if (invitationState.invitations.isNotEmpty)
                                  const Positioned(
                                    top: -3,
                                    right: -3,
                                    child: _BlinkingInvitationDot(),
                                  ),
                              ],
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

                      onCourseSelected: state.isBusy
                          ? null
                          : (project) {
                              context.read<TeamBloc>().add(
                                SelectProject(project: project),
                              );
                            },
                    ),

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

class _BlinkingInvitationDot extends StatefulWidget {
  const _BlinkingInvitationDot();

  @override
  State<_BlinkingInvitationDot> createState() => _BlinkingInvitationDotState();
}

class _BlinkingInvitationDotState extends State<_BlinkingInvitationDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
