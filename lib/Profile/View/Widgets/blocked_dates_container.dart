import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlockedDatesContainer extends StatelessWidget {
  const BlockedDatesContainer({super.key});

  static const _days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  static const _months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];

  /// "Sat, 20 Dec 2026". DateTime.weekday is 1 (Monday) to 7 (Sunday).
  static String _format(DateTime d) =>
      "${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}";

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _isBlocked(List<DtoBlockedDate> blockedDates, DateTime day) =>
      blockedDates.any((b) => _sameDay(b.date, day));

  Future<void> _pickDate(
    BuildContext context,
    List<DtoBlockedDate> blockedDates,
  ) async {
    final bloc = context.read<BlockedDatesBloc>(); // read it before the await
    bool isBlocked(DateTime day) => _isBlocked(blockedDates, day);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = today.add(const Duration(days: 365));

    // The picker asserts that its initial date is selectable, so start on the
    // first day that is not blocked yet.
    DateTime initialDate = today;
    while (isBlocked(initialDate) && initialDate.isBefore(lastDate)) {
      initialDate = initialDate.add(const Duration(days: 1));
    }
    if (isBlocked(initialDate)) return; // every day in the next year is blocked

    final picked = await showDatePicker(
      context: context,
      helpText: "Block a date",
      confirmText: "Block",
      firstDate: today, // past days can't be blocked (the API returns 400)
      lastDate: lastDate,
      initialDate: initialDate,
      selectableDayPredicate: (day) =>
          !isBlocked(day), // already blocked → grey
    );

    if (picked != null) bloc.add(AddBlockedDate(date: picked));
  }

  // Same confirmation box style as deleting an office hour.
  Future<void> _deleteBlockedDate(
    BuildContext context,
    DtoBlockedDate blockedDate,
  ) async {
    final bloc = context.read<BlockedDatesBloc>(); // read it before the await
    final color = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: color.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          "Unblock this date?",
          style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        content: Text(
          "Students will be able to book on ${_format(blockedDate.date)} "
          "again. Appointments cancelled when you blocked it stay cancelled.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color.error,
              foregroundColor: color.onError,
              minimumSize: const Size(100, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Unblock"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    bloc.add(DeleteBlockedDate(id: blockedDate.id));
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return BlocBuilder<BlockedDatesBloc, BlockedDatesState>(
      builder: (context, state) {
        final blockedDates = state.blockedDates;
        // One status for load, add and delete: the big spinner only shows while
        // there is nothing to show yet, so adding/deleting keeps the list visible.
        final bool isBusy = state.status == enStatus.loading;
        final bool isLoading = isBusy && blockedDates.isEmpty;

        // Same card style as the other profile cards (office hours, slot duration).
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          elevation: 0,
          color: color.surfaceContainer,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.event_busy_outlined, color: color.primary),
                    const SizedBox(width: 8),
                    Text(
                      "Blocked dates",
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: color.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "Students can't book on these days. Bookings already made on a "
                  "blocked day are cancelled.",
                  style: text.bodySmall?.copyWith(
                    color: color.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),

                if (isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (blockedDates.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        "No blocked dates",
                        style: text.bodyMedium?.copyWith(
                          color: color.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(blockedDates.length, (index) {
                      final blockedDate = blockedDates[index];
                      return InputChip(
                        avatar: Icon(Icons.block, size: 18, color: color.error),
                        label: Text(_format(blockedDate.date)),
                        backgroundColor: color.errorContainer,
                        labelStyle: TextStyle(color: color.onErrorContainer),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        // The delete icon only shows when onDeleted is set.
                        deleteIcon: Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: isBusy
                              ? color.onErrorContainer.withValues(alpha: 0.4)
                              : color.error,
                        ),
                        deleteButtonTooltipMessage: "Unblock date",
                        onDeleted: isBusy
                            ? null
                            : () => _deleteBlockedDate(context, blockedDate),
                      );
                    }),
                  ),

                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: isBusy
                        ? null
                        : () => _pickDate(context, blockedDates),
                    icon: isBusy
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add),
                    label: const Text("Block a date"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
