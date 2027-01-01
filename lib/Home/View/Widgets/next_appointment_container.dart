import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/new_appointment_screen.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Home/View/Widgets/home_section.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NextAppointmentContainer extends StatelessWidget {
  const NextAppointmentContainer({super.key});

  void _bookAppointment(BuildContext context) {
    final bloc = context.read<AppointmentBloc>();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: const NewAppointmentScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isProfessor =
        context.read<SettingsBloc>().state.userType == enUserType.professor;

    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final now = DateTime.now();
        final upcoming =
            state.appointments
                .where(
                  (a) =>
                      a.status == enAppointmentStatus.booked &&
                      a.startTime.isAfter(now),
                )
                .toList()
              ..sort((a, b) => a.startTime.compareTo(b.startTime));

        final Widget content;
        if (upcoming.isNotEmpty) {
          content = AppointmentCard(
            appointment: upcoming.first,
            showAttendee: isProfessor,
          );
        } else if (state.appointmentStatus == enStatus.initial ||
            state.appointmentStatus == enStatus.loading) {
          content = const HomeSummaryCard(
            icon: Icons.calendar_today_outlined,
            title: "Loading appointments…",
            loading: true,
          );
        } else if (state.appointmentStatus == enStatus.failure) {
          content = HomeSummaryCard(
            icon: Icons.calendar_today_outlined,
            title: "Unable to load appointments",
            error: true,
            actionLabel: "Retry",
            onAction: () =>
                context.read<AppointmentBloc>().add(LoadAppointments()),
          );
        } else {
          content = HomeSummaryCard(
            icon: Icons.calendar_today_outlined,
            title: "No upcoming appointments",
            // Professors don't book appointments.
            actionLabel: isProfessor ? null : "Book appointment",
            onAction: isProfessor ? null : () => _bookAppointment(context),
          );
        }

        return HomeSection(title: "Next appointment", children: [content]);
      },
    );
  }
}
