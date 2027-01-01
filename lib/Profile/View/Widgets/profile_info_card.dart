import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileInfoCard extends StatelessWidget {
  const ProfileInfoCard({super.key});

  Widget _detail(BuildContext context, IconData icon, String value) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final role = switch (context.read<SettingsBloc>().state.userType!) {
      enUserType.professor => "Professor",
      enUserType.student => "Student",
      enUserType.guest => "Guest",
    };

    return BlocBuilder<UserInfoBloc, UserInfoState>(
      builder: (context, state) {
        final student = state.student;
        final prof = state.prof;
        final guest = state.guest;

        return ProfilePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: color.primaryContainer,
                    foregroundColor: color.onPrimaryContainer,
                    child: const Icon(Icons.person_outline, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.name ?? role,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (state.name != null) ...[
                          const SizedBox(height: 4),
                          Text(role, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (state.status == enStatus.failure)
                RetryView(
                  message: state.errorMessage ?? "Failed to load your profile",
                  onRetry: () =>
                      context.read<UserInfoBloc>().add(LoadUserInfo()),
                ),
              if (state.status == enStatus.loading) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
              if (student != null) ...[
                _detail(
                  context,
                  Icons.school_outlined,
                  student.educationLevel.name,
                ),
                _detail(context, Icons.grade_outlined, "GPA ${student.gpa}"),
              ],
              if (prof != null)
                _detail(
                  context,
                  Icons.location_on_outlined,
                  prof.officeLocation,
                ),
              if (guest != null)
                _detail(context, Icons.phone_outlined, guest.phone),
            ],
          ),
        );
      },
    );
  }
}
