import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/new_appointment_screen.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_cubit.dart';
import 'package:appointments_projects_app/Home/View/Widgets/home_summary_container.dart';
import 'package:appointments_projects_app/Home/View/Widgets/next_appointment_container.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class HomeScreen extends StatefulWidget {
  final String userId;
  final enUserType userType;
  final bool isActive;
  final VoidCallback onViewAll;
  final VoidCallback? onViewTeams;
  final VoidCallback? onViewProjects;
  final String? userName;

  const HomeScreen({
    super.key,
    required this.userId,
    required this.userType,
    required this.isActive,
    required this.onViewAll,
    this.onViewTeams,
    this.onViewProjects,
    this.userName,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeSummaryCubit? _summary;

  @override
  void initState() {
    super.initState();
    _createSummary();
    if (widget.isActive) _summary?.load();
  }

  void _createSummary() {
    _summary = widget.userType == enUserType.student
        ? HomeSummaryCubit(userId: widget.userId)
        : null;
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final accountChanged =
        widget.userId != oldWidget.userId ||
        widget.userType != oldWidget.userType;
    if (accountChanged) {
      _summary?.close();
      _createSummary();
    }
    if (widget.isActive && !oldWidget.isActive) {
      // The existing shared appointment bloc is not owned by Home.
      context.read<AppointmentBloc>().add(LoadAppointments());
    }
    if (widget.isActive && (!oldWidget.isActive || accountChanged)) {
      _summary?.load();
    }
  }

  @override
  void dispose() {
    _summary?.close();
    super.dispose();
  }

  void _bookAppointment() {
    final bloc = context.read<AppointmentBloc>();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: NewAppointmentScreen(userId: widget.userId),
        ),
      ),
    );
  }

  String _displayName(HomeSummaryState? summary) {
    final provided = widget.userName?.trim() ?? "";
    if (provided.isNotEmpty) return provided;
    // Older accounts may not have a Firebase display name. Use the user's
    // actual membership name when available; never infer a name from email.
    for (final entry in summary?.entries ?? const <HomeProjectSummary>[]) {
      final team = entry.team;
      if (team == null) continue;
      for (final member in team.members) {
        if (member.studentId == widget.userId &&
            member.name.trim().isNotEmpty) {
          return member.name.trim();
        }
      }
    }
    return "";
  }

  Widget _body(BuildContext context, [HomeSummaryState? summary]) {
    final theme = Theme.of(context);
    final name = _displayName(summary);
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Text(
            name.isEmpty ? "Welcome" : "Welcome, $name",
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            MaterialLocalizations.of(context).formatFullDate(DateTime.now()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          NextAppointmentContainer(
            userType: widget.userType,
            onViewAll: widget.onViewAll,
            onBookAppointment: widget.userType == enUserType.professor
                ? null
                : _bookAppointment,
          ),
          if (summary != null) ...[
            const SizedBox(height: 20),
            HomeSummaryContainer(
              state: summary,
              onViewTeams: widget.onViewTeams,
              onViewProjects: widget.onViewProjects,
              onRetry: () => _summary?.load(),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    return Scaffold(
      appBar: AppBar(title: const Text("Home"), titleSpacing: 0),
      body: summary == null
          ? _body(context)
          : BlocBuilder<HomeSummaryCubit, HomeSummaryState>(
              bloc: summary,
              builder: (context, state) => _body(context, state),
            ),
    );
  }
}
