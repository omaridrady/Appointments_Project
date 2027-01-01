import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/attendance_dialog.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/cancel_appointment_dialog.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';

/// The appointment cards with their cancel and attendance buttons.
class AppointmentsList extends StatelessWidget {
  final List<DtoAppointment> appointments;
  final bool isProfessor;
  final bool isBusy; // while a request is running, the buttons are disabled
  final bool groupByWeek;

  const AppointmentsList({
    super.key,
    required this.appointments,
    required this.isProfessor,
    required this.isBusy,
    required this.groupByWeek,
  });

  Future<void> _cancel(BuildContext context, DtoAppointment appointment) async {
    final bloc = context.read<AppointmentBloc>(); // read it before the await
    final details = await showCancelAppointmentDialog(
      context,
      isProfessor: isProfessor,
    );

    if (details == null) return;

    bloc.add(
      CancelAppointment(id: appointment.id, cancellationReason: details.reason),
    );
  }

  Future<void> _markAttendance(
    BuildContext context,
    DtoAppointment appointment, {
    required bool isAttended,
  }) async {
    final bloc = context.read<AppointmentBloc>(); // read it before the await
    final confirmed = await showAttendanceDialog(
      context,
      isAttended: isAttended,
    );

    if (!confirmed) return;

    bloc.add(
      isAttended
          ? AttendedAppointment(id: appointment.id)
          : NoShowAppointment(id: appointment.id),
    );
  }

  Widget _card(BuildContext context, DtoAppointment appointment) {
    // Same rules as the API: only booked appointments can change;
    // cancel before the start time, attended/no-show after it.
    final isBooked = appointment.status == enAppointmentStatus.booked;
    final hasStarted = !appointment.startTime.isAfter(DateTime.now());

    return AppointmentCard(
      appointment: appointment,
      showAttendee: isProfessor,
      showCancel: isBooked && !hasStarted,
      onCancel: isBusy ? null : () => _cancel(context, appointment),
      showAttendanceActions: isProfessor && isBooked && hasStarted,
      onAttended: isBusy
          ? null
          : () => _markAttendance(context, appointment, isAttended: true),
      onNoShow: isBusy
          ? null
          : () => _markAttendance(context, appointment, isAttended: false),
    );
  }

  List<Widget> _weekSection(
    BuildContext context,
    String title,
    Iterable<DtoAppointment> items,
  ) {
    if (items.isEmpty) return [];

    return [
      Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      ...items.map((appointment) => _card(context, appointment)),
    ];
  }

  List<Widget> _groupedByWeek(BuildContext context) {
    // The week starts on Sunday.
    final now = DateTime.now();
    final weekStart = now.day - (now.weekday % 7);
    final nextWeekStart = DateTime(now.year, now.month, weekStart + 7);
    final laterStart = DateTime(now.year, now.month, weekStart + 14);

    final thisWeek = appointments.where(
      (a) => a.startTime.isBefore(nextWeekStart),
    );
    final nextWeek = appointments.where(
      (a) =>
          !a.startTime.isBefore(nextWeekStart) &&
          a.startTime.isBefore(laterStart),
    );
    final later = appointments.where((a) => !a.startTime.isBefore(laterStart));

    return [
      ..._weekSection(context, "This week", thisWeek),
      ..._weekSection(context, "Next week", nextWeek),
      ..._weekSection(context, "Later", later),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      children: groupByWeek
          ? _groupedByWeek(context)
          : appointments.map((a) => _card(context, a)).toList(),
    );
  }
}
