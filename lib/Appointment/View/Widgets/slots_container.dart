import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_slot_card.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';

/// The slots of the picked day.
class SlotsContainer extends StatelessWidget {
  final String profId;
  final DateTime selectedDate;
  final DtoSlots? selectedSlot;
  final ValueChanged<DtoSlots> onSlotSelected;

  const SlotsContainer({
    super.key,
    required this.profId,
    required this.selectedDate,
    required this.selectedSlot,
    required this.onSlotSelected,
  });

  String _slotRanges(BuildContext context, List<DtoSlots> slots) {
    String format(DateTime time) =>
        TimeOfDay.fromDateTime(time).format(context);

    final ranges = <String>[];
    var start = slots.first.startTime;
    var end = slots.first.endTime;

    for (final slot in slots.skip(1)) {
      if (slot.startTime.isAfter(end)) {
        ranges.add("${format(start)} – ${format(end)}");
        start = slot.startTime;
      }

      if (slot.endTime.isAfter(end)) {
        end = slot.endTime;
      }
    }

    ranges.add("${format(start)} – ${format(end)}");

    return ranges.join(" · ");
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final isBooking = state.appointmentStatus == enStatus.loading;
        final slotsLoading =
            state.slotStatus == enStatus.initial ||
            state.slotStatus == enStatus.loading;
        final failed = state.slotStatus == enStatus.failure;

        final slots =
            state.slots
                .where(
                  (slot) => DateUtils.isSameDay(slot.startTime, selectedDate),
                )
                .toList()
              ..sort((a, b) => a.startTime.compareTo(b.startTime));

        final availableCount = slots
            .where((slot) => slot.status == enSlotStatus.available)
            .length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dateLabel(selectedDate),
                    style: text.titleMedium?.copyWith(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 8),
                if (!slotsLoading && !failed && slots.isNotEmpty)
                  Text(
                    "$availableCount available",
                    style: text.bodySmall?.copyWith(
                      color: color.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
            if (!slotsLoading && !failed && slots.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(_slotRanges(context, slots), style: text.bodySmall),
            ],

            const SizedBox(height: 12),

            // Slots of the picked day are still loading
            if (slotsLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            // Loading the slots failed
            else if (failed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Text(
                      state.errorMessage ?? "Failed to load slots",
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<AppointmentBloc>().add(
                          LoadAppointmentSlots(
                            profId: profId,
                            date: selectedDate,
                          ),
                        );
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              )
            else if (slots.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy_outlined,
                      size: 32,
                      color: color.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "No slots on this day",
                      style: text.bodyMedium?.copyWith(
                        color: color.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 300 ? 3 : 2;

                  const gap = 8.0;

                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: slots.map((slot) {
                      return SizedBox(
                        width: width,
                        child: AppointmentSlotCard(
                          slot: slot,
                          isSelected: selectedSlot?.startTime == slot.startTime,
                          onTap:
                              slot.status == enSlotStatus.available &&
                                  !isBooking
                              ? () => onSlotSelected(slot)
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
    );
  }
}
