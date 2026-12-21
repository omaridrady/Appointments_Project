import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/book_appointment_button.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/booking_date_strip.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/booking_professor_card.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/slots_container.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';

// Uses the AppointmentBloc from login. The widget that opens this screen
// passes it with BlocProvider.value (see professor_search_container.dart).
class BookOfficeHoursScreen extends StatefulWidget {
  final DtoProf professor;
  final String userId;

  const BookOfficeHoursScreen({
    super.key,
    required this.professor,
    required this.userId,
  });

  @override
  State<BookOfficeHoursScreen> createState() => _BookOfficeHoursScreenState();
}

class _BookOfficeHoursScreenState extends State<BookOfficeHoursScreen> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  DtoSlots? _selectedSlot;

  @override
  void initState() {
    super.initState();
    _loadSlots(_selectedDate);
  }

  // The API returns the slots of one day, so they are loaded again
  // every time the user picks another day.
  void _loadSlots(DateTime date) {
    context.read<AppointmentBloc>().add(
      LoadAppointmentSlots(profId: widget.professor.id, date: date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final text = theme.textTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "Book office hours",
          style: text.titleMedium?.copyWith(
            fontSize: 18,
            color: color.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        toolbarHeight: 48,
        titleSpacing: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: BlocListener<AppointmentBloc, AppointmentState>(
          // Booking result: appointmentStatus goes from loading to
          // success or failure after AddAppointment.
          // isCurrent: react only while this screen is on top, so the
          // snack bar can't show twice while the screen is closing.
          listenWhen: (previous, current) =>
              previous.appointmentStatus == enStatus.loading &&
              current.appointmentStatus != enStatus.loading &&
              (ModalRoute.of(context)?.isCurrent ?? false),
          listener: (context, state) {
            if (state.appointmentStatus == enStatus.success) {
              // Booked. AddAppointment already added it to
              // state.appointments, so the lists update by themselves.
              AppSnackBar.success(context, "Appointment booked successfully");

              // Close the booking and New appointment screens and go back
              // to the first page (the app page from login). popUntil
              // never removes that first page.
              Navigator.of(context).popUntil((route) => route.isFirst);
              return;
            }

            // Booking failed (e.g. someone took the slot first):
            // show why and reload the day's slots.
            AppSnackBar.error(
              context,
              state.errorMessage ?? "Could not book this appointment",
            );
            setState(() => _selectedSlot = null);
            _loadSlots(_selectedDate);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
            children: [
              BookingProfessorCard(professor: widget.professor),
              const SizedBox(height: 24),
              BookingDateStrip(
                selectedDate: _selectedDate,
                onDateSelected: (date) {
                  setState(() {
                    _selectedSlot = null;
                    _selectedDate = date;
                  });
                  _loadSlots(date);
                },
              ),
              const SizedBox(height: 16),
              SlotsContainer(
                profId: widget.professor.id,
                selectedDate: _selectedDate,
                selectedSlot: _selectedSlot,
                onSlotSelected: (slot) => setState(() => _selectedSlot = slot),
              ),
              if (_selectedSlot != null) ...[
                const SizedBox(height: 24),
                BookAppointmentButton(
                  professor: widget.professor,
                  slot: _selectedSlot!,
                  userId: widget.userId,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
