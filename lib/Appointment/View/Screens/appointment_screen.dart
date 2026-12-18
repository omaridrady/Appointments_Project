import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_service.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/new_appointment_screen.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

enum AppointmentFilter { today, upcoming, past, cancelled }

class AppointmentScreen extends StatelessWidget {
  final enUserType userType;
  final String userId;

  const AppointmentScreen({
    super.key,
    required this.userType,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AppointmentBloc(
        fetchAppointments: () => AppointmentService.getAppointmentsForUser(
          userId: userId,
          userType: userType,
        ),
      )..add(LoadAppointments()),
      child: _AppointmentView(userType: userType, userId: userId),
    );
  }
}

class _AppointmentView extends StatefulWidget {
  final enUserType userType;
  final String userId;

  const _AppointmentView({required this.userType, required this.userId});

  @override
  State<_AppointmentView> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<_AppointmentView> {
  late AppointmentFilter selectedFilter;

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
              appointment.status != AppointmentStatus.cancelled;
        }).toList();

      case AppointmentFilter.upcoming:
        return appointments.where((appointment) {
          return appointment.status == AppointmentStatus.confirmed &&
              !appointment.startTime.isBefore(now);
        }).toList();

      case AppointmentFilter.past:
        return appointments.where((appointment) {
          return appointment.status != AppointmentStatus.cancelled &&
              appointment.startTime.isBefore(now);
        }).toList();

      case AppointmentFilter.cancelled:
        return appointments.where((appointment) {
          return appointment.status == AppointmentStatus.cancelled;
        }).toList();
    }
  }

  Future<void> _confirmCancellation(DtoAppointment appointment) async {
    final isProfessor = widget.userType == enUserType.professor;

    String reason = "";

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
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
                    setDialogState(() {
                      reason = value.trim();
                    });
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Keep appointment"),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: isProfessor && reason.isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const Text("Cancel appointment"),
            ),
          ],
        ),
      ),
    );

    if (!mounted || confirmed != true) return;

    final bloc = context.read<AppointmentBloc>();

    if (bloc.state.isBusy) return;

    bloc.add(
      CancelAppointment(
        appointmentId: appointment.id,
        userId: widget.userId,
        userType: widget.userType,
        cancellationReason: isProfessor ? reason : null,
      ),
    );
  }

  void _markAttendance(DtoAppointment appointment, AppointmentStatus status) {
    context.read<AppointmentBloc>().add(
      MarkAppointmentAttendance(
        appointmentId: appointment.id,
        userId: widget.userId,
        userType: widget.userType,
        status: status,
      ),
    );
  }

  Widget buildAppointmentCard(
    DtoAppointment appointment,
    AppointmentState state,
  ) {
    final isProfessor = widget.userType == enUserType.professor;

    final ownsAppointment = isProfessor
        ? appointment.professorId == widget.userId
        : appointment.userId == widget.userId;

    final hasStarted = !appointment.startTime.isAfter(DateTime.now());

    final isConfirmed = appointment.status == AppointmentStatus.confirmed;

    final canCancel = ownsAppointment && isConfirmed && !hasStarted;

    final canMarkAttendance =
        isProfessor && ownsAppointment && isConfirmed && hasStarted;

    final showNoShowCount =
        isProfessor &&
        appointment.attendeeType == enUserType.student &&
        appointment.userId != null;

    return AppointmentCard(
      appointment: appointment,
      showAttendee: isProfessor,

      noShowCount: showNoShowCount
          ? AppointmentService.getStudentNoShowCount(appointment.userId!)
          : null,

      showCancel: canCancel,

      isCancelling: state.cancellingAppointmentId == appointment.id,

      onCancel: canCancel && !state.isBusy
          ? () => _confirmCancellation(appointment)
          : null,

      showAttendanceActions: canMarkAttendance,

      isMarkingAttendance: state.markingAppointmentId == appointment.id,

      onAttended: canMarkAttendance && !state.isBusy
          ? () => _markAttendance(appointment, AppointmentStatus.attended)
          : null,

      onNoShow: canMarkAttendance && !state.isBusy
          ? () => _markAttendance(appointment, AppointmentStatus.noShow)
          : null,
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
            // Appointment filters
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,

                children: AppointmentFilter.values
                    .where(
                      (filter) =>
                          filter != AppointmentFilter.today ||
                          widget.userType == enUserType.professor,
                    )
                    .map((filter) {
                      final isSelected = selectedFilter == filter;

                      final label =
                          filter.name[0].toUpperCase() +
                          filter.name.substring(1);

                      final selectedBackground = switch (filter) {
                        AppointmentFilter.today => color.primaryContainer,
                        AppointmentFilter.upcoming => color.primaryContainer,
                        AppointmentFilter.past => const Color(0xFFFFF0C2),
                        AppointmentFilter.cancelled => const Color(0xFFFDE3E3),
                      };

                      final selectedForeground = switch (filter) {
                        AppointmentFilter.today => color.onPrimaryContainer,
                        AppointmentFilter.upcoming => color.onPrimaryContainer,
                        AppointmentFilter.past => const Color(0xFF926000),
                        AppointmentFilter.cancelled => const Color(0xFFB42318),
                      };

                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: selectedBackground,
                        backgroundColor: color.surfaceContainerHighest,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? selectedForeground
                              : color.onSurfaceVariant,
                        ),
                        checkmarkColor: selectedForeground,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onSelected: (selected) {
                          setState(() {
                            selectedFilter = filter;
                          });
                        },
                      );
                    })
                    .toList(),
              ),
            ),

            // Appointments list
            Expanded(
              child: BlocConsumer<AppointmentBloc, AppointmentState>(
                listenWhen: (previous, current) =>
                    previous.cancellationSuccess !=
                        current.cancellationSuccess ||
                    previous.cancellationErrorMessage !=
                        current.cancellationErrorMessage ||
                    previous.attendanceSuccess != current.attendanceSuccess ||
                    previous.attendanceErrorMessage !=
                        current.attendanceErrorMessage,

                listener: (context, state) {
                  if (state.cancellationSuccess) {
                    setState(() {
                      selectedFilter = AppointmentFilter.cancelled;
                    });

                    AppSnackBar.success(
                      context,
                      "Appointment cancelled successfully",
                    );
                  } else if (state.cancellationErrorMessage != null) {
                    AppSnackBar.error(context, state.cancellationErrorMessage!);
                  } else if (state.attendanceSuccess) {
                    AppSnackBar.success(
                      context,
                      "Attendance updated successfully",
                    );
                  } else if (state.attendanceErrorMessage != null) {
                    AppSnackBar.error(context, state.attendanceErrorMessage!);
                  }
                },

                builder: (context, state) {
                  if (state.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.errorMessage!),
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

                  if (state.isLoading || !state.isSuccess) {
                    return const Center(child: CircularProgressIndicator());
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
                      child: Text(
                        selectedFilter == AppointmentFilter.today
                            ? "No appointments today"
                            : "No appointments",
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
                      onPressed: () async {
                        final booked = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => NewAppointmentScreen(
                              userType: widget.userType,
                              userId: widget.userId,
                            ),
                          ),
                        );

                        if (!context.mounted || booked != true) {
                          return;
                        }

                        setState(() {
                          selectedFilter = AppointmentFilter.upcoming;
                        });

                        context.read<AppointmentBloc>().add(LoadAppointments());

                        AppSnackBar.success(
                          context,
                          "Appointment booked successfully",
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
