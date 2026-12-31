import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';

class BookingDateStrip extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const BookingDateStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  static const _bookingWindowDays = 14;
  static const _dayWidth = 58.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final isBooking = state.appointmentStatus == enStatus.loading;
        final today = DateUtils.dateOnly(DateTime.now());
        final color = Theme.of(context).colorScheme;
        final text = Theme.of(context).textTheme;

        return SizedBox(
          height: 94,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemExtent: _dayWidth,
            itemCount: _bookingWindowDays + 1,
            itemBuilder: (context, index) {
              final date = DateTime(today.year, today.month, today.day + index);
              final isToday = DateUtils.isSameDay(date, today);
              final selected = DateUtils.isSameDay(date, selectedDate);
              final unavailable =
                  selected &&
                  state.slotStatus == enStatus.success &&
                  state.slots.isEmpty;

              final background = unavailable
                  ? color.surfaceContainerHighest
                  : selected
                  ? color.primary
                  : color.surfaceContainer;

              final foreground = selected && !unavailable
                  ? color.onPrimary
                  : color.onSurface;
              final shape = StadiumBorder(
                side: BorderSide(
                  color: selected ? color.primary : const Color(0xFFDEE2E8),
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
                          onTap: isBooking || selected
                              ? null
                              : () => onDateSelected(date),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                shortWeekday(date),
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
                      unavailable
                          ? "No slots"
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
      },
    );
  }
}
