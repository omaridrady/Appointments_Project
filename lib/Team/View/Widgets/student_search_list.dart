import 'dart:async';

import 'package:appointments_projects_app/Helpers/app_search_field.dart';
import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The "Search students" tab: the students of the same course and professor.
class StudentSearchList extends StatefulWidget {
  const StudentSearchList({super.key});

  @override
  State<StudentSearchList> createState() => _StudentSearchListState();
}

class _StudentSearchListState extends State<StudentSearchList>
    with AutomaticKeepAliveClientMixin {
  Timer? _debounce;
  final _searchController = TextEditingController();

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
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        children: [
          AppSearchField(
            controller: _searchController,
            hintText: "Search students",
            onChanged: _onSearchChanged,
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
                  return RetryView(
                    message: state.errorMessage ?? "Failed to search students",
                    onRetry: () {
                      context.read<MemberSearchBloc>().add(
                        SearchMembers(name: _query),
                      );
                    },
                  );
                }

                if (state.students.isEmpty) {
                  return const EmptyView(
                    icon: Icons.person_search_outlined,
                    message: "No students found",
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: state.students.length,
                  itemBuilder: (context, index) {
                    return StudentCard(student: state.students[index]);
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
