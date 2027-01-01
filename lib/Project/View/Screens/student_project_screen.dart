import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_state.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/student_project_courses_container.dart';
import 'package:appointments_projects_app/Project/View/Widgets/student_team_project.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentProjectScreen extends StatelessWidget {
  const StudentProjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<SettingsBloc>().state.userId!;

    return MultiBlocProvider(
      providers: [
        BlocProvider<StudentProjectBloc>(
          create: (_) =>
              StudentProjectBloc(uid: uid)..add(LoadStudentProjects()),
        ),
        BlocProvider<SubmissionBloc>(create: (_) => SubmissionBloc(uid: uid)),
      ],
      child: MultiBlocListener(
        listeners: [
          // When the team is loaded, load its phases.
          BlocListener<StudentProjectBloc, StudentProjectState>(
            listenWhen: (prev, current) =>
                prev.teamStatus != current.teamStatus &&
                current.teamStatus == enStatus.success &&
                current.team != null,
            listener: (context, state) => context.read<SubmissionBloc>().add(
              LoadTeamMilestones(teamId: state.team!.id),
            ),
          ),
          statusListener<SubmissionBloc, SubmissionState>(
            status: (state) => state.submitStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Phase submitted",
          ),
          statusListener<SubmissionBloc, SubmissionState>(
            status: (state) => state.downloadStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "File saved",
          ),
        ],
        child: Scaffold(
          appBar: AppBar(title: const Text("Project")),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: const [
              StudentProjectCoursesContainer(),
              SizedBox(height: 12),
              StudentTeamProject(),
            ],
          ),
        ),
      ),
    );
  }
}
