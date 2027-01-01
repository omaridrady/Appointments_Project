import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/professor_project_courses_container.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_milestones_container.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_settings_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfessorProjectScreen extends StatelessWidget {
  const ProfessorProjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfessorProjectBloc(uid: context.read<SettingsBloc>().state.userId!)
            ..add(LoadProjectCourses()),
      child: MultiBlocListener(
        listeners: [
          statusListener<ProfessorProjectBloc, ProfessorProjectState>(
            status: (state) => state.addProjectStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Project created",
          ),
          statusListener<ProfessorProjectBloc, ProfessorProjectState>(
            status: (state) => state.editProjectStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Project updated",
          ),
          statusListener<ProfessorProjectBloc, ProfessorProjectState>(
            status: (state) => state.addMilestoneStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Phase added",
          ),
          statusListener<ProfessorProjectBloc, ProfessorProjectState>(
            status: (state) => state.editMilestoneStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Phase updated",
          ),
          statusListener<ProfessorProjectBloc, ProfessorProjectState>(
            status: (state) => state.deleteMilestoneStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Phase deleted",
          ),
        ],
        child: Scaffold(
          appBar: AppBar(title: const Text("Project")),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: const [
              ProfessorProjectCoursesContainer(),
              SizedBox(height: 12),
              ProjectSettingsCard(),
              ProjectMilestonesContainer(),
            ],
          ),
        ),
      ),
    );
  }
}
