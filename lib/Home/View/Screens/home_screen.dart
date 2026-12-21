import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Home/View/Widgets/next_appointment_container.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class HomeScreen extends StatefulWidget {
  final enUserType userType;
  final bool isActive;
  final VoidCallback onViewAll;

  const HomeScreen({
    super.key,
    required this.userType,
    required this.isActive,
    required this.onViewAll,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Uses the AppointmentBloc created after login (shared with the
  // appointments tab), so the bloc isn't created or closed here.
  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      context.read<AppointmentBloc>().add(LoadAppointments());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: NextAppointmentContainer(
        userType: widget.userType,
        onViewAll: widget.onViewAll,
      ),
    );
  }
}
