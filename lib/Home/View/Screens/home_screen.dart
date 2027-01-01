import 'package:appointments_projects_app/Home/Bloc/home_summary_bloc.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_event.dart';
import 'package:appointments_projects_app/Home/View/Widgets/home_summary_container.dart';
import 'package:appointments_projects_app/Home/View/Widgets/next_appointment_container.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Home/View/Widgets/welcome_header.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Uses the AppointmentBloc created after login (shared with the
// appointments tab), so it updates by itself after a booking.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<SettingsBloc>().state;

    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const WelcomeHeader(),
          const SizedBox(height: 20),
          const NextAppointmentContainer(),
          // Only students have teams and projects to summarize.
          if (user.userType == enUserType.student)
            BlocProvider(
              create: (_) =>
                  HomeSummaryBloc(uid: user.userId!)..add(LoadHomeSummary()),
              child: const HomeSummaryContainer(),
            ),
        ],
      ),
    );
  }
}
