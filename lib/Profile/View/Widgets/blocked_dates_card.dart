import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter/material.dart';

class BlockedDatesCard extends StatefulWidget {
  final List<DateTime>? blockedDates;
  final Future<void> Function(DateTime)? onBlockDate;
  final Future<void> Function(DateTime)? onUnblockDate;

  const BlockedDatesCard({
    super.key,
    this.blockedDates,
    this.onBlockDate,
    this.onUnblockDate,
  });

  @override
  State<BlockedDatesCard> createState() => _BlockedDatesCardState();
}

class _BlockedDatesCardState extends State<BlockedDatesCard> {
  bool _isSaving = false;

  static const _weekdays = [
    "Monday", "Tuesday", "Wednesday", "Thursday",
    "Friday", "Saturday", "Sunday",
  ];
  static const _months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
  ];

  String _dateLabel(DateTime date) {
    final year = date.year == DateTime.now().year ? "" : " ${date.year}";
    return "${_weekdays[date.weekday - 1]} ${date.day} "
        "${_months[date.month - 1]}$year";
  }

  bool _isBlocked(DateTime date) {
    return widget.blockedDates?.any(
      (blockedDate) => DateUtils.isSameDay(blockedDate, date),
    ) ?? false;
  }

  Future<void> _save(
    DateTime date,
    Future<void> Function(DateTime) change,
    String successMessage,
    String errorMessage,
  ) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await change(DateUtils.dateOnly(date));
      if (mounted) AppSnackBar.success(context, successMessage);
    } catch (_) {
      if (mounted) AppSnackBar.error(context, errorMessage);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _blockDate() async {
    final block = widget.onBlockDate;
    if (_isSaving || block == null || widget.blockedDates == null) return;

    final today = DateUtils.dateOnly(DateTime.now());
    final lastDate = DateTime(today.year + 10, 12, 31);
    var initialDate = today;

    // DatePicker requires its initial date to be selectable.
    while (_isBlocked(initialDate) && initialDate.isBefore(lastDate)) {
      initialDate = DateTime(
        initialDate.year, initialDate.month, initialDate.day + 1,
      );
    }
    if (_isBlocked(initialDate)) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
      selectableDayPredicate: (date) => !_isBlocked(date),
      helpText: "Choose date to block",
      confirmText: "Block date",
    );

    if (!mounted || picked == null) return;
    if (_isBlocked(picked)) {
      AppSnackBar.warning(context, "This date is already blocked.");
      return;
    }

    await _save(
      picked,
      block,
      "Date blocked.",
      "Could not block date. Try again.",
    );
  }

  Future<void> _unblockDate(DateTime date) async {
    final unblock = widget.onUnblockDate;
    if (_isSaving || unblock == null) return;

    final color = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: color.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          "Unblock date?",
          style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text("Remove the block for ${_dateLabel(date)}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(100, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Unblock"),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    await _save(
      date,
      unblock,
      "Date unblocked.",
      "Could not unblock date. Try again.",
    );
  }

  Widget _dateRow(BuildContext context, DateTime date) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final canUnblock = !_isSaving && widget.onUnblockDate != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.event_busy_outlined,
                color: color.onPrimaryContainer,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _dateLabel(date),
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "Blocked",
                    style: theme.textTheme.bodySmall?.copyWith(color: color.error),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: "Unblock date",
              onPressed: canUnblock ? () => _unblockDate(date) : null,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 21,
                color: canUnblock
                    ? color.error
                    : color.onSurfaceVariant.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final dates = widget.blockedDates
        ?.map(DateUtils.dateOnly)
        .toSet()
        .toList();
    dates?.sort();

    final canBlock = dates != null &&
        widget.onBlockDate != null && !_isSaving;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      elevation: 0,
      color: color.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Blocked Dates",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: color.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            if (dates == null || dates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    dates == null
                        ? "Blocked dates unavailable"
                        : "No blocked dates yet",
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              )
            else
              ...dates.map((date) => _dateRow(context, date)),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: color.primary,
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: Color(0xFFB1B5BD)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: canBlock ? _blockDate : null,
              icon: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add, size: 20),
              label: const Text("Block date"),
            ),
          ],
        ),
      ),
    );
  }
}
