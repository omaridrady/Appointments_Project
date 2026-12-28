import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/student_card.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

class MemberSearchScreen extends StatelessWidget {
  final int courseId;
  final String profId;
  final DtoTeam team;
  final String userId;

  const MemberSearchScreen({
    super.key,
    required this.courseId,
    required this.profId,
    required this.team,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    if (team.leaderId != userId ||
        team.members.length >= team.maxStudentNumber ||
        profId.trim().isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Find a new member")),
        body: const Center(child: Text("Member search is not available")),
      );
    }

    return BlocProvider(
      create: (_) =>
          MemberSearchBloc(
              courseId: courseId,
              profId: profId,
              teamId: team.id,
              leaderId: userId,
              existingMemberIds: team.members
                  .map((member) => member.studentId)
                  .toSet(),
            )
            ..add(LoadMemberRequests())
            ..add(SearchMembers(name: "")),

      child: BlocListener<MemberSearchBloc, MemberSearchState>(
        listenWhen: (previous, current) =>
            previous.invitationStatus != current.invitationStatus,

        listener: (context, state) {
          if (state.invitationStatus == enStatus.success) {
            AppSnackBar.success(context, "Invitation sent");
          }

          if (state.invitationStatus == enStatus.failure) {
            AppSnackBar.error(
              context,
              state.invitationErrorMessage ?? "Failed to send invitation",
            );
          }
        },

        child: DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text("Find a new member"),
              bottom: const TabBar(
                tabs: [
                  Tab(text: "Team requests"),
                  Tab(text: "Search students"),
                ],
              ),
            ),

            body: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      team.courseName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),

                  const Expanded(
                    child: TabBarView(
                      children: [_MemberRequestsList(), _StudentSearchList()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MemberRequestsList extends StatelessWidget {
  const _MemberRequestsList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MemberSearchBloc, MemberSearchState>(
      builder: (context, state) {
        if (state.requestsStatus == enStatus.initial ||
            state.requestsStatus == enStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.requestsStatus == enStatus.failure) {
          return _RetryView(
            message:
                state.requestsErrorMessage ?? "Failed to load team requests",
            onRetry: () {
              context.read<MemberSearchBloc>().add(LoadMemberRequests());
            },
          );
        }

        if (state.requests.isEmpty) {
          return const Center(child: Text("No team requests found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: state.requests.length,
          itemBuilder: (context, index) {
            final request = state.requests[index];

            return StudentCard(
              student: request.student,
              message: request.message,

              invitationSent: state.sentStudentIds.contains(request.student.id),

              isInviting: state.invitingStudentId == request.student.id,

              invitationBusy: state.invitationStatus == enStatus.loading,

              onInvite: () {
                context.read<MemberSearchBloc>().add(
                  SendInvitationToStudent(studentId: request.student.id),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _StudentSearchList extends StatefulWidget {
  const _StudentSearchList();

  @override
  State<_StudentSearchList> createState() => _StudentSearchListState();
}

class _StudentSearchListState extends State<_StudentSearchList>
    with AutomaticKeepAliveClientMixin {
  Timer? _debounce;

  String _query = "";
  bool _waitingForSearch = false;

  @override
  bool get wantKeepAlive => true;

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    setState(() {
      _query = value.trim();
      _waitingForSearch = true;
    });

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      context.read<MemberSearchBloc>().add(SearchMembers(name: _query));

      setState(() {
        _waitingForSearch = false;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: "Search by student name",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: BlocBuilder<MemberSearchBloc, MemberSearchState>(
              builder: (context, state) {
                if (_waitingForSearch ||
                    state.searchStatus == enStatus.initial ||
                    state.searchStatus == enStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.searchStatus == enStatus.failure) {
                  return _RetryView(
                    message:
                        state.searchErrorMessage ?? "Failed to search students",
                    onRetry: () {
                      context.read<MemberSearchBloc>().add(
                        SearchMembers(name: _query),
                      );
                    },
                  );
                }

                if (state.students.isEmpty) {
                  return const Center(child: Text("No students found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: state.students.length,
                  itemBuilder: (context, index) {
                    final student = state.students[index];

                    return StudentCard(
                      student: student,

                      invitationSent: state.sentStudentIds.contains(student.id),

                      isInviting: state.invitingStudentId == student.id,

                      invitationBusy:
                          state.invitationStatus == enStatus.loading,

                      onInvite: () {
                        context.read<MemberSearchBloc>().add(
                          SendInvitationToStudent(studentId: student.id),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RetryView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _RetryView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text("Retry")),
        ],
      ),
    );
  }
}
