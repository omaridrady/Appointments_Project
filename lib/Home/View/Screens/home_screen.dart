import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_service.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class HomeScreen extends StatefulWidget {
  final enUserType userType;
  final String userId;
  final bool isActive;
  final VoidCallback? onViewAll;

  const HomeScreen({
    super.key,
    required this.userType,
    required this.userId,
    this.isActive = true,
    this.onViewAll,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppointmentBloc _bloc;

  @override
  void initState() {
    super.initState();

    _bloc = AppointmentBloc(
      fetchAppointments: () => AppointmentService.getAppointmentsForUser(
        userId: widget.userId,
        userType: widget.userType,
      ),
    )..add(LoadAppointments());
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _bloc.add(LoadAppointments());
    }
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: BlocBuilder<AppointmentBloc, AppointmentState>(
        bloc: _bloc,
        builder: (context, state) {
          if (state.errorMessage != null) {
            return Center(
              child: TextButton(
                onPressed: () => _bloc.add(LoadAppointments()),
                child: const Text("Failed to load appointments. Retry"),
              ),
            );
          }

          if (state.isLoading || !state.isSuccess) {
            return const Center(child: CircularProgressIndicator());
          }

          final now = DateTime.now();

          final upcoming = state.appointments.where((appointment) {
            return appointment.status == AppointmentStatus.confirmed &&
                appointment.startTime.isAfter(now);
          }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));

          return ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text("Next appointment", style: text.titleMedium),
                  ),
                  if (widget.onViewAll != null)
                    TextButton(
                      onPressed: widget.onViewAll,
                      child: const Text("View all"),
                    ),
                ],
              ),
              if (upcoming.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text("No upcoming appointments")),
                )
              else
                AppointmentCard(appointment: upcoming.first),
            ],
          );
        },
      ),
    );
  }
}
