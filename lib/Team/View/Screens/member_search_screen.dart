import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/member_requests_list.dart';
import 'package:appointments_projects_app/Team/View/Widgets/student_search_list.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The team leader looks for new members here (opened by MyTeamCard).
class MemberSearchScreen extends StatelessWidget {
  final int courseId;
  final String profId;
  final DtoTeam team;

  const MemberSearchScreen({
    super.key,
    required this.courseId,
    required this.profId,
    required this.team,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (_) =>
          MemberSearchBloc(
              uid: context.read<SettingsBloc>().state.userId!,
              courseId: courseId,
              profId: profId,
              team: team,
            )
            ..add(LoadMemberRequests())
            ..add(SearchMembers(name: "")),
      child: MultiBlocListener(
        listeners: [
          statusListener<MemberSearchBloc, MemberSearchState>(
            status: (state) => state.inviteStatus,
            errorMessage: (state) => state.errorMessage,
            successMessage: "Invitation sent",
          ),
        ],
        child: DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text("Find members"),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorPadding: const EdgeInsets.all(4),
                      indicator: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      dividerColor: Colors.transparent,
                      labelColor: colors.onPrimaryContainer,
                      unselectedLabelColor: colors.onSurfaceVariant,
                      tabs: const [
                        Tab(text: "Team requests"),
                        Tab(text: "Search students"),
                      ],
                    ),
                  ),
                ),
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
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),

                  const Expanded(
                    child: TabBarView(
                      children: [MemberRequestsList(), StudentSearchList()],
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
