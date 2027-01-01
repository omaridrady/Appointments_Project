import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/assign_students_button.dart';
import 'package:appointments_projects_app/Team/View/Widgets/course_teams_container.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_team_courses_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfessorTeamScreen extends StatelessWidget {
  const ProfessorTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfessorTeamBloc(uid: context.read<SettingsBloc>().state.userId!)
            ..add(LoadProfessorCourses()),
      child: MultiBlocListener(
        listeners: [
          statusListener<ProfessorTeamBloc, ProfessorTeamState>(
            status: (state) => state.assignStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Students assigned to teams",
          ),
        ],
        child: Scaffold(
          appBar: AppBar(title: const Text("Teams")),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: const [
              ProfessorTeamCoursesContainer(),
              SizedBox(height: 12),
              AssignStudentsButton(),
              CourseTeamsContainer(),
            ],
          ),
        ),
      ),
    );
  }
}
