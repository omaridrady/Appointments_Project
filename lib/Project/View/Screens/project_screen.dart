import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Project/View/Screens/professor_project_screen.dart';
import 'package:appointments_projects_app/Project/View/Screens/student_project_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProjectScreen extends StatelessWidget {
  const ProjectScreen({super.key});

  // Guests don't have this tab (see pages_navigator.dart).
  @override
  Widget build(BuildContext context) {
    final userType = context.read<SettingsBloc>().state.userType;

    return userType == enUserType.professor
        ? const ProfessorProjectScreen()
        : const StudentProjectScreen();
  }
}
