import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/add_office_hour_dialog.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hour_card.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OfficeHoursContainer extends StatelessWidget {
  final int? slotDuration;

  final Future<void> Function(DtoOfficeHour)? onEdit;
  final Future<void> Function(DtoOfficeHour)? onDelete;

  const OfficeHoursContainer({
    super.key,
    this.slotDuration,
    this.onEdit,
    this.onDelete,
  });

  Future<void> _editOfficeHour(
    BuildContext context,
    DtoOfficeHour officeHour,
  ) async {
    final edit = onEdit;
    if (edit == null) return;
    final updated = await showDialog<DtoOfficeHour>(
      context: context,
      builder: (_) => AddOfficeHourDialog(initialOfficeHour: officeHour),
    );
    if (!context.mounted || updated == null) return;

    try {
      await edit(updated);
      if (context.mounted) {
        AppSnackBar.success(context, "Office hour updated.");
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.error(context, "Could not update office hour. Try again.");
      }
    }
  }

  Future<void> _deleteOfficeHour(
    BuildContext context,
    DtoOfficeHour officeHour,
  ) async {
    final delete = onDelete;
    if (delete == null) return;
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
          "Delete office hour?",
          style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        content: const Text(
          "Remove this office hour from your weekly schedule?",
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
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;

    try {
      await delete(officeHour);
      if (context.mounted) {
        AppSnackBar.success(context, "Office hour deleted.");
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.error(context, "Could not delete office hour. Try again.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return BlocBuilder<OfficeHoursBloc, OfficeHoursState>(
      builder: (context, state) {
        final officeHours = state.officeHours;
        // One status for load and add: the big spinner only shows while there
        // is nothing to show yet, so adding keeps the list visible.
        final bool isBusy = state.status == enStatus.loading;
        final bool isFirstLoad = isBusy && officeHours.isEmpty;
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
                  "Office Hours",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                if (isFirstLoad)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        color: color.onPrimaryContainer,
                      ),
                    ),
                  )
                else if (officeHours.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: Text("No office hours yet")),
                  )
                else
                  ...officeHours.map(
                    (officeHour) => OfficeHourCard(
                      day: officeHour.day,
                      startTime: officeHour.startTime,
                      endTime: officeHour.endTime,
                      slotDuration: slotDuration,
                      onEdit: onEdit == null
                          ? null
                          : () => _editOfficeHour(context, officeHour),
                      onDelete: onDelete == null
                          ? null
                          : () => _deleteOfficeHour(context, officeHour),
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isBusy
                        ? null
                        : () async {
                            final bloc = context.read<OfficeHoursBloc>();
                            final DtoOfficeHour? officeHour =
                                await showDialog<DtoOfficeHour>(
                                  context: context,
                                  builder: (e) => const AddOfficeHourDialog(),
                                );
                            if (officeHour != null) {
                              bloc.add(AddOfficeHour(officeHour: officeHour));
                            }
                          },
                    child: isBusy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: color.onPrimary,
                            ),
                          )
                        : const Text("+ Add office hour"),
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
