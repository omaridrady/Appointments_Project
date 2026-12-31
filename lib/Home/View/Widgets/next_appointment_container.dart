import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Home/View/Widgets/home_section.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class NextAppointmentContainer extends StatelessWidget {
  final enUserType userType;
  final VoidCallback onViewAll;
  final VoidCallback? onBookAppointment;

  const NextAppointmentContainer({
    super.key,
    required this.userType,
    required this.onViewAll,
    this.onBookAppointment,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final hasError = state.appointmentStatus == enStatus.failure;
        final loading =
            state.appointmentStatus == enStatus.initial ||
            state.appointmentStatus == enStatus.loading;

        // Keep the existing booked/upcoming selection unchanged.
        final now = DateTime.now();
        final upcoming = state.appointments.where((appointment) {
          return appointment.status == enAppointmentStatus.booked &&
              appointment.startTime.isAfter(now);
        }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));

        return HomeSection(
          title: "Next appointment",
          onViewAll: upcoming.isNotEmpty ? onViewAll : null,
          children: [
            if (upcoming.isEmpty && loading)
              const HomeSummaryCard(
                icon: Icons.calendar_today_outlined,
                title: "Loading appointments…",
                loading: true,
              )
            else if (upcoming.isEmpty && hasError)
              HomeSummaryCard(
                icon: Icons.calendar_today_outlined,
                title: "Unable to load appointments",
                error: true,
                actionLabel: "Retry",
                onAction: () =>
                    context.read<AppointmentBloc>().add(LoadAppointments()),
              )
            else if (upcoming.isEmpty)
              HomeSummaryCard(
                icon: Icons.calendar_today_outlined,
                title: "No upcoming appointments",
                actionLabel: onBookAppointment != null
                    ? "Book appointment"
                    : "View appointments",
                onAction: onBookAppointment ?? onViewAll,
              )
            else ...[
              AppointmentCard(
                appointment: upcoming.first,
                showAttendee: userType == enUserType.professor,
              ),
              if (hasError)
                HomeSummaryCard(
                  icon: Icons.refresh,
                  title: "Couldn't refresh appointments",
                  error: true,
                  actionLabel: "Retry",
                  onAction: () =>
                      context.read<AppointmentBloc>().add(LoadAppointments()),
                ),
            ],
          ],
        );
      },
    );
  }
}
