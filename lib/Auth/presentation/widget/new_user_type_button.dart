import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/guest_login_screen.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/login_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewUserTypeButton extends StatelessWidget {
  final enUserType userType;
  const NewUserTypeButton({super.key, required this.userType});

  IconData get _icon => switch (userType) {
    enUserType.student => Icons.school_outlined,
    enUserType.professor => Icons.cast_for_education_outlined,
    enUserType.guest => Icons.waving_hand_outlined,
  };

  String get _title => switch (userType) {
    enUserType.student => "Student",
    enUserType.professor => "Professor",
    enUserType.guest => "Guest",
  };

  String get _subtitle => switch (userType) {
    enUserType.student => "Book appointments and join project teams",
    enUserType.professor => "Manage your office hours and supervise teams",
    enUserType.guest => "Quick access with just your phone number",
  };

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (context) => AuthBloc(userType: userType),
          child: userType == enUserType.guest
              ? GuestLoginScreen()
              : LoginScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(20);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: color.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: color.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: color.primaryContainer),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          splashColor: color.primaryContainer,
          highlightColor: color.primaryContainer.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Icon badge
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: color.primaryContainer,
                  ),
                  child: Icon(_icon, color: color.onPrimaryContainer, size: 28),
                ),
                SizedBox(width: 16),

                // Title + description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title,
                        style: text.titleMedium?.copyWith(
                          color: color.onSurface,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(_subtitle, style: text.bodySmall),
                    ],
                  ),
                ),
                SizedBox(width: 8),

                // Arrow
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.primaryContainer,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: color.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
