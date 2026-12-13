import 'package:appointments_projects_app/Auth/presentation/widget/new_user_type_button.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';

class NewUserTypeScreen extends StatelessWidget {
  const NewUserTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Appointments", style: text.titleLarge?.copyWith(fontSize: 35)),
                SizedBox(height: 8),
                Text(
                  "How will you use the app?",
                  style: text.bodyMedium?.copyWith(
                    color: color.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 32),

                NewUserTypeButton(userType: enUserType.student),
                SizedBox(height: 14),
                NewUserTypeButton(userType: enUserType.professor),
                SizedBox(height: 14),
                NewUserTypeButton(userType: enUserType.guest),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
