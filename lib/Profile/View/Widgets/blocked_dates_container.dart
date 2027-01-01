import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';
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

  // The errors from add and delete are shown by the listeners in
  // profile_screen.dart.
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
        scrollable: true,
        title: Text(
          "Unblock this date?",
          style: Theme.of(
            dialogContext,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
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
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: color.error,
              foregroundColor: color.onError,
              minimumSize: const Size(100, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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

        final bool isBusy = state.isBusy;
        final bool isLoading = state.status == enStatus.loading;
        final bool isAdding = state.addStatus == enStatus.loading;

        // Same card style as the other profile cards (office hours, slot duration).
        return ProfilePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Blocked dates", style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                "Blocking a date prevents new bookings and cancels existing ones.",
                style: text.bodySmall?.copyWith(color: color.onSurfaceVariant),
              ),
              const SizedBox(height: 12),

              if (state.status == enStatus.failure)
                RetryView(
                  message: state.errorMessage ?? "Failed to load blocked dates",
                  onRetry: () =>
                      context.read<BlockedDatesBloc>().add(LoadBlockedDates()),
                )
              else if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (blockedDates.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_busy_outlined,
                          size: 36,
                          color: color.onSurfaceVariant.withValues(alpha: 0.65),
                        ),
                        const SizedBox(height: 10),
                        Text("No blocked dates", style: text.bodySmall),
                      ],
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
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: color.primary,
                    side: BorderSide(
                      color: isBusy ? color.outlineVariant : color.primary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isBusy
                      ? null
                      : () => _pickDate(context, blockedDates),
                  icon: isAdding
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
        );
      },
    );
  }
}
