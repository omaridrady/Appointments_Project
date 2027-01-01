import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_header_card.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_milestones_container.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The professor sees the work of one team and comments on it.
class ProfessorTeamProjectScreen extends StatelessWidget {
  final DtoProfTeam team;
  final String courseName;

  const ProfessorTeamProjectScreen({
    super.key,
    required this.team,
    required this.courseName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SubmissionBloc(uid: context.read<SettingsBloc>().state.userId!)
            ..add(LoadTeamMilestones(teamId: team.id)),
      child: MultiBlocListener(
        listeners: [
          statusListener<SubmissionBloc, SubmissionState>(
            status: (state) => state.commentStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Comment saved",
          ),
          statusListener<SubmissionBloc, SubmissionState>(
            status: (state) => state.downloadStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "File saved",
          ),
        ],
        child: Scaffold(
          appBar: AppBar(title: const Text("Team project")),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              children: [
                TeamHeaderCard(
                  teamName: team.name,
                  courseName: courseName,
                  memberCount: team.members.length,
                ),
                const SizedBox(height: 16),
                const TeamMilestonesContainer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
