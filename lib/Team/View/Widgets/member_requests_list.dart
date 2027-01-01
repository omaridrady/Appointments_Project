import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The "Team requests" tab: the students who posted that they need a team.
class MemberRequestsList extends StatelessWidget {
  const MemberRequestsList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MemberSearchBloc, MemberSearchState>(
      builder: (context, state) {
        if (state.requestsStatus == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load team requests",
            onRetry: () =>
                context.read<MemberSearchBloc>().add(LoadMemberRequests()),
          );
        }
        if (state.requestsStatus != enStatus.success) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.requests.isEmpty) {
          return const Center(
            child: EmptyView(
              icon: Icons.groups_outlined,
              message: "No team requests yet",
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          itemCount: state.requests.length,
          itemBuilder: (context, index) {
            final request = state.requests[index];

            return StudentCard(
              student: request.student,
              message: request.message,
            );
          },
        );
      },
    );
  }
}
