import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';

enum AppointmentFilter {
  today,
  upcoming,
  past,
  cancelled;

  /// The appointments that belong to this filter, in the order they are shown.
  List<DtoAppointment> apply(List<DtoAppointment> appointments) {
    final now = DateTime.now();

    final result = appointments.where((appointment) {
      final start = appointment.startTime;
      final status = appointment.status;

      return switch (this) {
        today =>
          DateUtils.isSameDay(start, now) &&
              status != enAppointmentStatus.cancelled,
        upcoming =>
          status == enAppointmentStatus.booked && !start.isBefore(now),
        past => status != enAppointmentStatus.cancelled && start.isBefore(now),
        cancelled => status == enAppointmentStatus.cancelled,
      };
    }).toList();

    // Today and upcoming: the nearest first. Past and cancelled: the newest first.
    final nearestFirst = this == today || this == upcoming;
    result.sort(
      (a, b) => nearestFirst
          ? a.startTime.compareTo(b.startTime)
          : b.startTime.compareTo(a.startTime),
    );

    return result;
  }
}

/// The chips that choose which appointments are shown.
class AppointmentFilterBar extends StatelessWidget {
  final AppointmentFilter selectedFilter;
  final bool showToday; // only professors have the "Today" filter
  final ValueChanged<AppointmentFilter> onSelected;

  const AppointmentFilterBar({
    super.key,
    required this.selectedFilter,
    required this.showToday,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filters = AppointmentFilter.values
        .where((filter) => filter != AppointmentFilter.today || showToday)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // All the chips in one row, or in 2 columns (or 1) if they don't fit.
          const gap = 8.0;
          final minWidth = MediaQuery.textScalerOf(context).scale(76);
          bool fits(int columns) =>
              constraints.maxWidth >= columns * minWidth + (columns - 1) * gap;

          final columns = fits(filters.length)
              ? filters.length
              : filters.length == 4 && fits(2)
              ? 2
              : 1;
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;

          return Wrap(
            spacing: gap,
            runSpacing: 6,
            children: filters.map((filter) {
              final isSelected = selectedFilter == filter;
              final label =
                  filter.name[0].toUpperCase() + filter.name.substring(1);

              final (background, foreground) = switch (filter) {
                AppointmentFilter.past =>
                  isDark
                      ? (const Color(0xFF42320F), const Color(0xFFFAD77E))
                      : (const Color(0xFFFFF0C2), const Color(0xFF805400)),
                AppointmentFilter.cancelled => (
                  color.errorContainer,
                  color.onErrorContainer,
                ),
                _ => (color.primaryContainer, color.onPrimaryContainer),
              };

              return SizedBox(
                width: width,
                child: ChoiceChip(
                  label: Center(child: Text(label)),
                  selected: isSelected,
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  labelPadding: EdgeInsets.zero,
                  selectedColor: background,
                  backgroundColor: color.surfaceContainerHighest,
                  labelStyle: TextStyle(
                    color: isSelected ? foreground : color.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (_) => onSelected(filter),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
