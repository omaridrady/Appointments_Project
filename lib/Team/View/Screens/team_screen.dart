import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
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
        body: BlocBuilder<TeamBloc, TeamState>(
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

            return ListView(
              children: [
                Text(
                  "Choose your course to view or manage your team.",
                  style: text.bodySmall,
                ),
                CourseCard(courses: state.projects),
              ],
            );
          },
        ),
      ),
    );
  }
}
