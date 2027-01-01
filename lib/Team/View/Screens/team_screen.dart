import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/View/Screens/professor_team_screen.dart';
import 'package:appointments_projects_app/Team/View/Screens/student_team_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  // Guests don't have this tab (see pages_navigator.dart).
  @override
  Widget build(BuildContext context) {
    final userType = context.read<SettingsBloc>().state.userType;

    return userType == enUserType.professor
        ? const ProfessorTeamScreen()
        : const StudentTeamScreen();
  }
}
