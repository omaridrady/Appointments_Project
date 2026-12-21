import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/student_skills_card.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_settings_card.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hours_container.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/blocked_dates_container.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/slot_duration_card.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_info_card.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';

class ProfileScreen extends StatelessWidget {
  final enUserType userType;
  final Future<void> Function()? onLogout;

  const ProfileScreen({super.key, required this.userType, this.onLogout});

  void _showError(BuildContext context, String? message) {
    if (message != null) AppSnackBar.error(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final isProfessor = userType == enUserType.professor;
    final content = SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        children: [
          ProfileInfoCard(userType: userType),
          if (userType == enUserType.student) const StudentSkillsCard(),
          if (isProfessor) ...[
            const SlotDurationCard(),
            const OfficeHoursContainer(),
            const BlockedDatesContainer(),
          ],
          ProfileSettingsCard(onLogout: onLogout),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      // Only professors have these blocs (see login_screen.dart). Each listener
      // only reacts to its own bloc, so the errors never mix.
      body: isProfessor
          ? MultiBlocListener(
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
                      (current.status == enStatus.failure ||
                          current.status == enStatus.success),

                  listener: (context, state) {
                    if (state.status == enStatus.failure) {
                      return _showError(context, state.errorMessage);
                    }
                    if (state.status == enStatus.success) {
                      context.read<AppointmentBloc>().add(LoadAppointments());
                    }
                  },
                ),
              ],
              child: content,
            )
          : content,
    );
  }
}
