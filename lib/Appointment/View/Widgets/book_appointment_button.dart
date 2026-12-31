import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/booking_purpose_dialog.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';

/// Asks for the meeting purpose, then books the picked slot.
class BookAppointmentButton extends StatelessWidget {
  final DtoProf professor;
  final DtoSlots slot;
  final String userId;

  const BookAppointmentButton({
    super.key,
    required this.professor,
    required this.slot,
    required this.userId,
  });

  Future<void> _confirmBooking(BuildContext context) async {
    final bloc = context.read<AppointmentBloc>(); // read it before the await
    final details = await showBookingPurposeDialog(
      context,
      professor: professor,
      slot: slot,
    );

    if (details == null) return;

    // The API reads startTime, endTime and reason from this body
    // (dtoCreateAppointment) and ignores the other fields.
    bloc.add(
      AddAppointment(
        appointment: DtoAppointment(
          id: 0,
          startTime: slot.startTime,
          endTime: slot.endTime,
          reason: details.note == null
              ? details.purpose.label
              : "${details.purpose.label}: ${details.note}",
          status: enAppointmentStatus.booked,
          profId: professor.id,
          profName: professor.name,
          officeLocation: professor.officeLocation,
        ),
        visitorId: userId,
        profId: professor.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);

    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final isBooking = state.appointmentStatus == enStatus.loading;

        return FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color.primary,
            foregroundColor: color.onPrimary,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: isBooking ? null : () => _confirmBooking(context),
          child: isBooking
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  "Book ${dateLabel(slot.startTime, short: true)} · "
                  "${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(slot.startTime)).toLowerCase()}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        );
      },
    );
  }
}
