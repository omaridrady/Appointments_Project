import 'package:appointments_projects_app/Appointment/View/Widgets/booking_purpose_dialog.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_slot_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_slot_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_slot_state.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_slot_card.dart';

class BookOfficeHoursScreen extends StatelessWidget {
  final DtoProf professor;

  final enUserType userType;
  final String userId;

  const BookOfficeHoursScreen({
    super.key,
    required this.professor,
    required this.userType,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppointmentSlotBloc(
        professorId: professor.id,
        slotDuration: professor.slotDuration,
      )..add(LoadAppointmentSlots()),
      child: _BookOfficeHoursView(
        professor: professor,
        userType: userType,
        userId: userId,
      ),
    );
  }
}

class _BookOfficeHoursView extends StatefulWidget {
  final DtoProf professor;

  final enUserType userType;
  final String userId;

  const _BookOfficeHoursView({
    required this.professor,
    required this.userType,
    required this.userId,
  });

  @override
  State<_BookOfficeHoursView> createState() => _BookOfficeHoursViewState();
}

class _BookOfficeHoursViewState extends State<_BookOfficeHoursView> {
  late final DateTime _today;
  late final DateTime _lastDate;
  late DateTime _selectedDate;
  late DateTime _weekStart;
  DtoAppointmentSlot? _selectedSlot;

  final days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

  DateTime _addDays(DateTime date, int count) {
    return DateTime(date.year, date.month, date.day + count);
  }

  DateTime _startOfWeek(DateTime date) {
    return _addDays(date, -(date.weekday % 7));
  }

  bool _isSelectable(DateTime date) {
    return !date.isBefore(_today) && !date.isAfter(_lastDate);
  }

  @override
  void initState() {
    super.initState();

    _today = DateUtils.dateOnly(DateTime.now());

    _lastDate = _addDays(_today, AppointmentSlotService.bookingWindowDays);

    final nextFreeSlot = widget.professor.nextFreeSlot;

    _selectedDate = nextFreeSlot == null
        ? _today
        : DateUtils.dateOnly(nextFreeSlot.toLocal());

    if (!_isSelectable(_selectedDate)) {
      _selectedDate = _today;
    }

    _weekStart = _startOfWeek(_selectedDate);
  }

  List<DtoAppointmentSlot> _slotsForDay(
    List<DtoAppointmentSlot> slots,
    DateTime date,
  ) {
    return slots
        .where((slot) => DateUtils.isSameDay(slot.startTime, date))
        .toList();
  }

  void _changeWeek(int offset, List<DtoAppointmentSlot> slots) {
    final start = _addDays(_weekStart, offset * 7);

    var selected = start.isBefore(_today) ? _today : start;

    for (final slot in slots) {
      final date = DateUtils.dateOnly(slot.startTime);

      if (!date.isBefore(start) && date.isBefore(_addDays(start, 7))) {
        selected = date;
        break;
      }
    }

    setState(() {
      _weekStart = start;
      _selectedDate = selected;
      _selectedSlot = null;
    });
  }

  Future<void> _confirmBooking(DtoAppointmentSlot slot) async {
    final details = await showBookingPurposeDialog(
      context,
      professor: widget.professor,
      slot: slot,
      userId: widget.userId,
      userType: widget.userType,
    );

    if (!mounted || details == null) return;

    context.read<AppointmentSlotBloc>().add(
      BookAppointment(
        userId: widget.userId,
        userType: widget.userType,
        professor: widget.professor,
        slot: slot,
        meetingType: details.meetingType,
        teamId: details.teamId,
        reason: details.purpose.label,
        note: details.note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final text = theme.textTheme;
    final localizations = MaterialLocalizations.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Book office hours"),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBar:
          BlocBuilder<AppointmentSlotBloc, AppointmentSlotState>(
            builder: (context, state) {
              final slot = _selectedSlot;

              if (slot == null || !state.isSuccess) {
                return const SizedBox.shrink();
              }

              final date = localizations.formatMediumDate(slot.startTime);

              final time = localizations.formatTimeOfDay(
                TimeOfDay.fromDateTime(slot.startTime),
              );

              return SafeArea(
                top: false,
                minimum: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: state.isBooking || state.bookingSuccess
                      ? null
                      : () => _confirmBooking(slot),
                  child: state.isBooking
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text("Book $date · $time"),
                        ),
                ),
              );
            },
          ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<AppointmentSlotBloc, AppointmentSlotState>(
          listenWhen: (previous, current) =>
              previous.bookingSuccess != current.bookingSuccess ||
              previous.bookingErrorMessage != current.bookingErrorMessage,
          listener: (context, state) {
            if (state.bookingSuccess) {
              Navigator.of(context).pop(true);
            } else if (state.bookingErrorMessage != null) {
              AppSnackBar.error(context, state.bookingErrorMessage!);

              setState(() {
                _selectedSlot = null;
              });

              context.read<AppointmentSlotBloc>().add(LoadAppointmentSlots());
            }
          },
          builder: (context, state) {
            if (state.isLoading ||
                (!state.isSuccess && state.errorMessage == null)) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage != null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.errorMessage!),
                    TextButton(
                      onPressed: () {
                        context.read<AppointmentSlotBloc>().add(
                          LoadAppointmentSlots(),
                        );
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              );
            }

            final slots = _slotsForDay(state.slots, _selectedDate);

            final availableCount = slots
                .where((slot) => slot.status == SlotStatus.available)
                .length;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.surfaceContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.professor.name, style: text.titleMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 16,
                            color: color.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "${widget.professor.slotDuration} min per slot",
                            style: text.bodySmall?.copyWith(
                              color: color.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: "Previous week",
                      onPressed: _weekStart.isAfter(_startOfWeek(_today))
                          ? () => _changeWeek(-1, state.slots)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        localizations.formatMonthYear(_weekStart),
                        textAlign: TextAlign.center,
                        style: text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: "Next week",
                      onPressed: !_addDays(_weekStart, 7).isAfter(_lastDate)
                          ? () => _changeWeek(1, state.slots)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),

                Row(
                  children: List.generate(7, (index) {
                    final date = _addDays(_weekStart, index);

                    final enabled = _isSelectable(date);

                    final selected = DateUtils.isSameDay(date, _selectedDate);

                    final daySlots = _slotsForDay(state.slots, date);

                    final blocked =
                        daySlots.isNotEmpty &&
                        daySlots.every(
                          (slot) => slot.status == SlotStatus.blocked,
                        );

                    final background = selected
                        ? color.primaryContainer
                        : blocked
                        ? color.errorContainer
                        : color.surfaceContainer;

                    final foreground = !enabled
                        ? color.onSurface.withValues(alpha: 0.35)
                        : selected
                        ? color.onPrimaryContainer
                        : blocked
                        ? color.onErrorContainer
                        : color.onSurface;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Material(
                          color: background,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: enabled
                                ? () => setState(() {
                                    if (!DateUtils.isSameDay(
                                      _selectedDate,
                                      date,
                                    )) {
                                      _selectedSlot = null;
                                    }

                                    _selectedDate = date;
                                  })
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Column(
                                children: [
                                  Text(
                                    days[index],
                                    style: text.bodySmall?.copyWith(
                                      color: foreground,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${date.day}",
                                    style: text.bodyMedium?.copyWith(
                                      color: foreground,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        localizations.formatMediumDate(_selectedDate),
                        style: text.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${slots.length} slots · $availableCount free",
                      style: text.bodySmall,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (slots.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text("No slots on this day")),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 300 ? 3 : 2;

                      const gap = 8.0;

                      final width =
                          (constraints.maxWidth - gap * (columns - 1)) /
                          columns;

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: slots.map((slot) {
                          return SizedBox(
                            width: width,
                            child: AppointmentSlotCard(
                              slot: slot,
                              isSelected:
                                  _selectedSlot?.startTime == slot.startTime,
                              onTap: slot.status == SlotStatus.available
                                  ? () => setState(() {
                                      _selectedSlot = slot;
                                    })
                                  : null,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
