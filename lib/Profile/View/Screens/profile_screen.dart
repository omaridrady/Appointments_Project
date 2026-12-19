import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/blocked_dates_container.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hours_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showError(BuildContext context, String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      // Each listener only reacts to its own bloc, so an office hours error
      // can never show up because of a blocked date and the other way round.
      body: MultiBlocListener(
        listeners: [
          BlocListener<OfficeHoursBloc, OfficeHoursState>(
            listenWhen: (prev, current) =>
                prev.status != current.status &&
                current.status == enStatus.failure,
            listener: (context, state) =>
                _showError(context, state.errorMessage),
          ),
          BlocListener<BlockedDatesBloc, BlockedDatesState>(
            listenWhen: (prev, current) =>
                prev.status != current.status &&
                current.status == enStatus.failure,
            listener: (context, state) =>
                _showError(context, state.errorMessage),
          ),
        ],
        // Scrolls so the two cards don't overflow on small screens.
        child: SingleChildScrollView(
          child: Column(
            children: [
              const OfficeHoursContainer(),
              const SizedBox(height: 12),
              const BlockedDatesContainer(),
            ],
          ),
        ),
      ),
    );
  }
}
