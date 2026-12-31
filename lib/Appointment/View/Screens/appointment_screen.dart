import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/new_appointment_screen.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

enum AppointmentFilter { today, upcoming, past, cancelled }

// The AppointmentBloc is created once after login (login_screen.dart),
// so this screen only reads it; it doesn't create its own.
class AppointmentScreen extends StatefulWidget {
  final enUserType userType;
  final String userId;

  const AppointmentScreen({
    super.key,
    required this.userType,
    required this.userId,
  });

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  late AppointmentFilter selectedFilter;
  ({int id, enAppointmentStatus status})? _pendingAction;

  @override
  void initState() {
    super.initState();

    selectedFilter = widget.userType == enUserType.professor
        ? AppointmentFilter.today
        : AppointmentFilter.upcoming;
  }

  List<DtoAppointment> filteredAppointments(List<DtoAppointment> appointments) {
    final now = DateTime.now();

    switch (selectedFilter) {
      case AppointmentFilter.today:
        return appointments.where((appointment) {
          return DateUtils.isSameDay(appointment.startTime, now) &&
              appointment.status != enAppointmentStatus.cancelled;
        }).toList();

      case AppointmentFilter.upcoming:
        return appointments.where((appointment) {
          return appointment.status == enAppointmentStatus.booked &&
              !appointment.startTime.isBefore(now);
        }).toList();

      case AppointmentFilter.past:
        return appointments.where((appointment) {
          return appointment.status != enAppointmentStatus.cancelled &&
              appointment.startTime.isBefore(now);
        }).toList();

      case AppointmentFilter.cancelled:
        return appointments.where((appointment) {
          return appointment.status == enAppointmentStatus.cancelled;
        }).toList();
    }
  }

  Future<void> _confirmCancellation(DtoAppointment appointment) async {
    final bloc = context.read<AppointmentBloc>(); // read it before the await
    final isProfessor = widget.userType == enUserType.professor;
    final color = Theme.of(context).colorScheme;

    String reason = "";

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          backgroundColor: color.surfaceContainer,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text("Cancel appointment?"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isProfessor
                    ? "Enter the reason for cancelling this appointment."
                    : "Are you sure you want to cancel this appointment?",
              ),
              if (isProfessor) ...[
                const SizedBox(height: 16),
                TextField(
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "Cancellation reason *",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setDialogState(() => reason = value.trim());
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Keep"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color.error,
                foregroundColor: color.onError,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              // The professor must write a reason; the student doesn't.
              onPressed: isProfessor && reason.isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const Text("Cancel booking"),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true ||
        !mounted ||
        bloc.state.appointmentStatus == enStatus.loading) {
      return;
    }

    _pendingAction = (
      id: appointment.id,
      status: enAppointmentStatus.cancelled,
    );

    bloc.add(
      CancelAppointment(
        id: appointment.id,
        cancellationReason: isProfessor ? reason : null,
      ),
    );
  }

  Future<void> _confirmAttendance(
    DtoAppointment appointment,
    enAppointmentStatus status,
  ) async {
    final bloc = context.read<AppointmentBloc>(); // read it before the await
    final isAttended = status == enAppointmentStatus.attended;
    final color = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: color.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(isAttended ? "Mark as attended?" : "Mark as no-show?"),
        content: const Text("This can't be changed later."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isAttended ? color.primary : color.error,
              foregroundColor: isAttended ? color.onPrimary : color.onError,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isAttended ? "Attended" : "No-show"),
          ),
        ],
      ),
    );

    if (confirmed != true ||
        !mounted ||
        bloc.state.appointmentStatus == enStatus.loading) {
      return;
    }

    _pendingAction = (id: appointment.id, status: status);

    bloc.add(
      isAttended
          ? AttendedAppointment(id: appointment.id)
          : NoShowAppointment(id: appointment.id),
    );
  }

  Widget buildAppointmentCard(
    DtoAppointment appointment,
    AppointmentState state,
  ) {
    final isProfessor = widget.userType == enUserType.professor;

    // Same rules as the API: only booked appointments can change;
    // cancel before the start time, attended/no-show after it.
    final isBooked = appointment.status == enAppointmentStatus.booked;
    final hasStarted = !appointment.startTime.isAfter(DateTime.now());

    final canCancel = isBooked && !hasStarted;
    final canMarkAttendance = isProfessor && isBooked && hasStarted;

    // While any request is running, the buttons are disabled.
    final isBusy = state.appointmentStatus == enStatus.loading;

    return AppointmentCard(
      appointment: appointment,
      showAttendee: isProfessor,
      showCancel: canCancel,
      onCancel: isBusy ? null : () => _confirmCancellation(appointment),
      showAttendanceActions: canMarkAttendance,
      onAttended: isBusy
          ? null
          : () => _confirmAttendance(appointment, enAppointmentStatus.attended),
      onNoShow: isBusy
          ? null
          : () => _confirmAttendance(appointment, enAppointmentStatus.noShow),
    );
  }

  List<Widget> buildGroupedAppointments(
    List<DtoAppointment> items,
    AppointmentState state,
  ) {
    final now = DateTime.now();

    final thisWeekStart = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday % 7),
    );

    final nextWeekStart = DateTime(
      thisWeekStart.year,
      thisWeekStart.month,
      thisWeekStart.day + 7,
    );

    final laterStart = DateTime(
      thisWeekStart.year,
      thisWeekStart.month,
      thisWeekStart.day + 14,
    );

    final thisWeek = items.where((appointment) {
      return appointment.startTime.isBefore(nextWeekStart);
    }).toList();

    final nextWeek = items.where((appointment) {
      return !appointment.startTime.isBefore(nextWeekStart) &&
          appointment.startTime.isBefore(laterStart);
    }).toList();

    final later = items.where((appointment) {
      return !appointment.startTime.isBefore(laterStart);
    }).toList();

    return [
      ...buildWeekSection("This week", thisWeek, state),
      ...buildWeekSection("Next week", nextWeek, state),
      ...buildWeekSection("Later", later, state),
    ];
  }

  List<Widget> buildWeekSection(
    String title,
    List<DtoAppointment> items,
    AppointmentState state,
  ) {
    if (items.isEmpty) {
      return [];
    }

    return [
      Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),

      ...items.map((appointment) => buildAppointmentCard(appointment, state)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    final color = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text("Appointments"),
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final filters = AppointmentFilter.values
                      .where(
                        (filter) =>
                            filter != AppointmentFilter.today ||
                            widget.userType == enUserType.professor,
                      )
                      .toList();

                  const gap = 8.0;
                  final minWidth = MediaQuery.textScalerOf(context).scale(76);

                  final columns =
                      constraints.maxWidth >=
                          filters.length * minWidth + (filters.length - 1) * gap
                      ? filters.length
                      : filters.length == 4 &&
                            constraints.maxWidth >= 2 * minWidth + gap
                      ? 2
                      : 1;

                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;

                  return Wrap(
                    spacing: gap,
                    runSpacing: 6,
                    children: filters.map((filter) {
                      final selected = selectedFilter == filter;
                      final dark =
                          Theme.of(context).brightness == Brightness.dark;

                      final (
                        selectedBackground,
                        selectedForeground,
                      ) = switch (filter) {
                        AppointmentFilter.past =>
                          dark
                              ? (
                                  const Color(0xFF42320F),
                                  const Color(0xFFFAD77E),
                                )
                              : (
                                  const Color(0xFFFFF0C2),
                                  const Color(0xFF805400),
                                ),
                        AppointmentFilter.cancelled => (
                          color.errorContainer,
                          color.onErrorContainer,
                        ),
                        _ => (color.primaryContainer, color.onPrimaryContainer),
                      };
                      final label =
                          filter.name[0].toUpperCase() +
                          filter.name.substring(1);

                      return SizedBox(
                        width: width,
                        child: ChoiceChip(
                          label: Center(child: Text(label)),
                          selected: selected,
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          labelPadding: EdgeInsets.zero,
                          selectedColor: selectedBackground,
                          backgroundColor: color.surfaceContainerHighest,
                          labelStyle: TextStyle(
                            color: selected
                                ? selectedForeground
                                : color.onSurfaceVariant,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (_) {
                            setState(() => selectedFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),

            // Appointments list
            Expanded(
              child: BlocConsumer<AppointmentBloc, AppointmentState>(
                listenWhen: (previous, current) =>
                    previous.appointmentStatus != current.appointmentStatus &&
                    (current.appointmentStatus == enStatus.success ||
                        current.appointmentStatus == enStatus.failure),

                listener: (context, state) {
                  final action = _pendingAction;
                  _pendingAction = null;

                  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;

                  if (state.appointmentStatus == enStatus.failure) {
                    if (state.appointments.isNotEmpty || action != null) {
                      AppSnackBar.error(
                        context,
                        state.errorMessage ?? "Something went wrong",
                      );
                    }
                  } else if (action != null &&
                      state.appointments.any(
                        (item) =>
                            item.id == action.id &&
                            item.status == action.status,
                      )) {
                    final message = switch (action.status) {
                      enAppointmentStatus.cancelled =>
                        "Appointment cancelled successfully",
                      enAppointmentStatus.attended => "Marked as attended",
                      enAppointmentStatus.noShow => "Marked as no-show",
                      enAppointmentStatus.booked =>
                        "Appointment booked successfully",
                    };

                    AppSnackBar.success(context, message);
                  }
                },

                builder: (context, state) {
                  final isEmpty = state.appointments.isEmpty;

                  // Nothing loaded yet: big spinner.
                  if (isEmpty &&
                      (state.appointmentStatus == enStatus.initial ||
                          state.appointmentStatus == enStatus.loading)) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Loading failed and there is nothing to show: error + retry.
                  if (isEmpty && state.appointmentStatus == enStatus.failure) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage ?? "Failed to load appointments",
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              context.read<AppointmentBloc>().add(
                                LoadAppointments(),
                              );
                            },
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    );
                  }

                  final visibleAppointments =
                      filteredAppointments(state.appointments)..sort((a, b) {
                        if (selectedFilter == AppointmentFilter.upcoming ||
                            selectedFilter == AppointmentFilter.today) {
                          return a.startTime.compareTo(b.startTime);
                        }

                        return b.startTime.compareTo(a.startTime);
                      });

                  if (visibleAppointments.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_busy_outlined,
                            size: 48,
                            color: color.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            switch (selectedFilter) {
                              AppointmentFilter.today =>
                                "No appointments today",
                              AppointmentFilter.upcoming =>
                                "No upcoming appointments",
                              AppointmentFilter.past => "No past appointments",
                              AppointmentFilter.cancelled =>
                                "No cancelled appointments",
                            },
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: color.onSurfaceVariant),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView(
                    key: ValueKey(selectedFilter),
                    padding: const EdgeInsets.only(top: 4, bottom: 8),

                    children: selectedFilter == AppointmentFilter.upcoming
                        ? buildGroupedAppointments(visibleAppointments, state)
                        : visibleAppointments
                              .map(
                                (appointment) =>
                                    buildAppointmentCard(appointment, state),
                              )
                              .toList(),
                  );
                },
              ),
            ),

            // New appointment button
            if (widget.userType != enUserType.professor)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FloatingActionButton.extended(
                      onPressed: () {
                        // A pushed screen is not under the providers from
                        // login, so the same AppointmentBloc is passed along.
                        final appointmentBloc = context.read<AppointmentBloc>();

                        // The booking screen shows the success message and
                        // comes back here with popUntil; the new appointment
                        // is already in the bloc's list.
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: appointmentBloc,
                              child: NewAppointmentScreen(
                                userId: widget.userId,
                              ),
                            ),
                          ),
                        );
                      },
                      elevation: 0,
                      icon: const Icon(Icons.add),
                      label: const Text("New appointment"),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
