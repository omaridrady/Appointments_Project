import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/build_team_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/invitations_button.dart';
import 'package:appointments_projects_app/Team/View/Widgets/my_team_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/team_courses_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentTeamScreen extends StatelessWidget {
  const StudentTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<SettingsBloc>().state.userId!;

    return MultiBlocProvider(
      providers: [
        BlocProvider<TeamBloc>(
          create: (_) => TeamBloc(uid: uid)..add(LoadProjects()),
        ),
        BlocProvider<ReceivedInvitationsBloc>(
          create: (_) =>
              ReceivedInvitationsBloc(uid: uid)..add(LoadInvitations()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          statusListener<TeamBloc, TeamState>(
            status: (state) => state.addRequestStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Request posted",
          ),
          statusListener<TeamBloc, TeamState>(
            status: (state) => state.deleteRequestStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Request deleted",
          ),
          statusListener<TeamBloc, TeamState>(
            status: (state) => state.addTeamStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Team created",
          ),
          statusListener<TeamBloc, TeamState>(
            status: (state) => state.leaveTeamStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "You left the team",
          ),
          statusListener<TeamBloc, TeamState>(
            status: (state) => state.removeMemberStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Member removed",
          ),
          statusListener<TeamBloc, TeamState>(
            status: (state) => state.changeLeaderStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Team leader changed",
          ),

          // The errors of this bloc are shown by the invitations screen.
          BlocListener<ReceivedInvitationsBloc, ReceivedInvitationsState>(
            listenWhen: (prev, current) =>
                prev.acceptStatus != current.acceptStatus &&
                current.acceptStatus == enStatus.success,
            listener: (context, state) {
              AppSnackBar.success(context, "You joined the team");
              context.read<TeamBloc>().add(
                LoadProjects(selectProjectId: state.acceptedTeam!.projectId),
              );
            },
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            title: const Text("Teams"),
            actions: const [InvitationsButton()],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            // MyTeamCard is for a student with a team, and BuildTeamCard for a
            // student without one, so only one of them is visible.
            children: const [
              TeamCoursesContainer(),
              SizedBox(height: 12),
              MyTeamCard(),
              BuildTeamCard(),
            ],
          ),
        ),
      ),
    );
  }
}
