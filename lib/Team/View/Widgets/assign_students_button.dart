import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/random_assignment_dialog.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Puts the students without a team in random teams.
class AssignStudentsButton extends StatelessWidget {
  const AssignStudentsButton({super.key});

  Future<void> _assign(BuildContext context, DtoProject project) async {
    final bloc = context.read<ProfessorTeamBloc>(); // read it before the await
    final teamSize = await showRandomAssignmentDialog(
      context,
      minSize: project.minStudentNumber,
      maxSize: project.maxStudentNumber,
    );
    if (teamSize == null) return;

    bloc.add(AssignRandomTeams(courseId: project.courseId, teamSize: teamSize));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfessorTeamBloc, ProfessorTeamState>(
      builder: (context, state) {
        final project = state.project;
        if (project == null) return const SizedBox.shrink();

        final isAssigning = state.assignStatus == enStatus.loading;

        return FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: isAssigning ? null : () => _assign(context, project),
          icon: isAssigning
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.shuffle),
          label: const Text("Assign remaining students"),
        );
      },
    );
  }
}
