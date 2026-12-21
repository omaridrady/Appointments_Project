import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class NextAppointmentContainer extends StatelessWidget {
  final enUserType userType;
  final VoidCallback onViewAll;

  const NextAppointmentContainer({
    super.key,
    required this.userType,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final isEmpty = state.appointments.isEmpty;

        if (isEmpty &&
            (state.appointmentStatus == enStatus.initial ||
                state.appointmentStatus == enStatus.loading)) {
          return const Center(child: CircularProgressIndicator());
        }

        if (isEmpty && state.appointmentStatus == enStatus.failure) {
          return Center(
            child: TextButton(
              onPressed: () =>
                  context.read<AppointmentBloc>().add(LoadAppointments()),
              child: const Text("Failed to load appointments. Retry"),
            ),
          );
        }

        final now = DateTime.now();

        final upcoming = state.appointments.where((appointment) {
          return appointment.status == enAppointmentStatus.booked &&
              appointment.startTime.isAfter(now);
        }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));

        return ListView(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text("Next appointment", style: text.titleMedium),
                ),
                TextButton(onPressed: onViewAll, child: const Text("View all")),
              ],
            ),
            if (upcoming.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text("No upcoming appointments")),
              )
            else
              AppointmentCard(
                appointment: upcoming.first,
                showAttendee: userType == enUserType.professor,
              ),
          ],
        );
      },
    );
  }
}
