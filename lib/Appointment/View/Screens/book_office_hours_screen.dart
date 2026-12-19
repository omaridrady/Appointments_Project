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
  late final ScrollController _dateScrollController;
  DtoAppointmentSlot? _selectedSlot;

  static const _dayWidth = 58.0;
  static const _weekdays = [
    "Sunday",
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
  ];
  static const _months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
  ];

  DateTime _addDays(DateTime date, int count) {
    return DateTime(date.year, date.month, date.day + count);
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

    final selectedIndex = DateTime.utc(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    ).difference(DateTime.utc(_today.year, _today.month, _today.day)).inDays;

    _dateScrollController = ScrollController(
      initialScrollOffset: selectedIndex >= 5
          ? (selectedIndex - 2) * _dayWidth
          : 0.0,
    );
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  List<DtoAppointmentSlot> _slotsForDay(
    List<DtoAppointmentSlot> slots,
    DateTime date,
  ) {
    return slots
        .where((slot) => DateUtils.isSameDay(slot.startTime, date))
        .toList();
  }

  String _initials(String name) {
    final cleanName = name
        .replaceFirst(RegExp(r'^\s*Dr\.?\s+', caseSensitive: false), '')
        .trim();
    if (cleanName.isEmpty) return "?";
    final parts = cleanName.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return "${parts.first[0]}${parts.last[0]}".toUpperCase();
  }

  String _dateLabel(DateTime date, {bool short = false}) {
    final weekday = _weekdays[date.weekday % 7];
    final month = _months[date.month - 1];
    return short
        ? "${weekday.substring(0, 3)} ${date.day} ${month.substring(0, 3)}"
        : "$weekday ${date.day} $month";
  }

  Widget _professorCard(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final professor = widget.professor;
    final hasLocation = professor.officeLocation.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.primaryContainer,
            foregroundColor: color.onPrimaryContainer,
            child: Text(
              _initials(professor.name),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  professor.name,
                  style: text.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color.onSurface,
                  ),
                ),
                if (professor.department.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    professor.department,
                    style: text.bodySmall?.copyWith(
                      color: color.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      hasLocation ? Icons.location_on_outlined : Icons.schedule,
                      size: 16,
                      color: color.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        hasLocation
                            ? "${professor.officeLocation} · ${professor.slotDuration} min slots"
                            : "${professor.slotDuration} min slots",
                        style: text.bodySmall?.copyWith(
                          color: color.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateStrip(BuildContext context, List<DtoAppointmentSlot> slots) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SizedBox(
      height: 94,
      child: ListView.builder(
        controller: _dateScrollController,
        scrollDirection: Axis.horizontal,
        itemExtent: _dayWidth,
        itemCount: AppointmentSlotService.bookingWindowDays + 1,
        itemBuilder: (context, index) {
          final date = _addDays(_today, index);
          final isToday = DateUtils.isSameDay(date, _today);
          final selected = DateUtils.isSameDay(date, _selectedDate);
          final daySlots = _slotsForDay(slots, date);
          final blocked =
              daySlots.isNotEmpty &&
              daySlots.every((slot) => slot.status == SlotStatus.blocked);

          final background = selected
              ? color.primary
              : blocked
              ? const Color(0xFFEBEFF5)
              : color.surfaceContainer;
          final foreground = selected
              ? color.onPrimary
              : blocked
              ? color.onSurfaceVariant
              : color.onSurface;
          final shape = StadiumBorder(
            side: BorderSide(
              color: selected
                  ? color.primary
                  : blocked
                  ? const Color(0xFFEBEFF5)
                  : const Color(0xFFDEE2E8),
            ),
          );

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 70,
                  child: Material(
                    color: background,
                    shape: shape,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      customBorder: shape,
                      onTap: _isSelectable(date)
                          ? () => setState(() {
                              if (!DateUtils.isSameDay(_selectedDate, date)) {
                                _selectedSlot = null;
                              }
                              _selectedDate = date;
                            })
                          : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _weekdays[date.weekday % 7].substring(0, 3),
                            style: text.bodySmall?.copyWith(
                              color: foreground,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            "${date.day}",
                            style: text.bodyMedium?.copyWith(
                              color: foreground,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          SizedBox(
                            height: 6,
                            child: isToday
                                ? const DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF7BC49),
                                      shape: BoxShape.circle,
                                    ),
                                    child: SizedBox(width: 6, height: 6),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  blocked
                      ? "Blocked"
                      : isToday
                      ? "Today"
                      : "",
                  style: text.bodySmall?.copyWith(
                    fontSize: 10,
                    color: color.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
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

            final selectedSlot = _selectedSlot;

            return ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
              children: [
                _professorCard(context),
                const SizedBox(height: 24),
                _dateStrip(context, state.slots),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dateLabel(_selectedDate),
                        style: text.titleMedium?.copyWith(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${slots.length} slots · $availableCount free",
                      style: text.bodySmall?.copyWith(
                        color: color.onSurfaceVariant,
                        fontSize: 11,
                      ),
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
                if (selectedSlot != null && state.isSuccess) ...[
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: color.primary,
                      foregroundColor: color.onPrimary,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: state.isBooking || state.bookingSuccess
                        ? null
                        : () => _confirmBooking(selectedSlot),
                    child: state.isBooking
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            "Book ${_dateLabel(selectedSlot.startTime, short: true)} · "
                            "${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(selectedSlot.startTime)).toLowerCase()}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
