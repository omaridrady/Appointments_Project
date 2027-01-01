import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/blocked_dates_container.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hours_container.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_info_card.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_settings_card.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/slot_duration_card.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/student_skills_card.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userType = context.read<SettingsBloc>().state.userType!;

    final content = SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        children: [
          const ProfileInfoCard(),
          if (userType == enUserType.student) const StudentSkillsCard(),
          if (userType == enUserType.professor) ...[
            const SlotDurationCard(),
            const OfficeHoursContainer(),
            const BlockedDatesContainer(),
          ],
          const ProfileSettingsCard(),
        ],
      ),
    );

    // Each user type only has its own blocs (see login_screen.dart).
    // The loading errors are shown by the widgets, with a "Retry" button.
    final listeners = switch (userType) {
      enUserType.professor => [
        statusListener<OfficeHoursBloc, OfficeHoursState>(
          status: (state) => state.addStatus,
          errorMessage: (state) => state.errorMessage,
        ),
        statusListener<OfficeHoursBloc, OfficeHoursState>(
          status: (state) => state.editStatus,
          errorMessage: (state) => state.errorMessage,
        ),
        statusListener<OfficeHoursBloc, OfficeHoursState>(
          status: (state) => state.deleteStatus,
          errorMessage: (state) => state.errorMessage,
        ),
        statusListener<BlockedDatesBloc, BlockedDatesState>(
          status: (state) => state.addStatus,
          errorMessage: (state) => state.errorMessage,
          // Blocking a date cancels its appointments, so load them again.
          onSuccess: (context, _) =>
              context.read<AppointmentBloc>().add(LoadAppointments()),
        ),
        statusListener<BlockedDatesBloc, BlockedDatesState>(
          status: (state) => state.deleteStatus,
          errorMessage: (state) => state.errorMessage,
        ),
      ],
      enUserType.student => [
        statusListener<SkillsBloc, SkillsState>(
          status: (state) => state.addStatus,
          errorMessage: (state) => state.errorMessage,
        ),
        statusListener<SkillsBloc, SkillsState>(
          status: (state) => state.removeStatus,
          errorMessage: (state) => state.errorMessage,
        ),
      ],
      enUserType.guest => null,
    };

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: listeners == null
          ? content
          : MultiBlocListener(listeners: listeners, child: content),
    );
  }
}
