import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/add_office_hour_dialog.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hour_card.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OfficeHoursContainer extends StatelessWidget {
  const OfficeHoursContainer({super.key});

  // The errors from add, edit and delete are shown by the listeners in
  // profile_screen.dart.
  Future<void> _editOfficeHour(
    BuildContext context,
    DtoOfficeHour officeHour,
  ) async {
    final bloc = context.read<OfficeHoursBloc>();
    final updated = await showDialog<DtoOfficeHour>(
      context: context,
      builder: (_) => AddOfficeHourDialog(initialOfficeHour: officeHour),
    );
    if (updated == null) return;

    bloc.add(EditOfficeHour(officeHour: updated));
  }

  Future<void> _deleteOfficeHour(
    BuildContext context,
    DtoOfficeHour officeHour,
  ) async {
    final bloc = context.read<OfficeHoursBloc>();
    final color = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: color.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        scrollable: true,
        title: Text(
          "Delete office hour?",
          style: Theme.of(
            dialogContext,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        content: const Text(
          "Remove this office hour from your weekly schedule?",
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
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    bloc.add(DeleteOfficeHour(id: officeHour.id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return BlocBuilder<OfficeHoursBloc, OfficeHoursState>(
      builder: (context, state) {
        final officeHours = state.officeHours;

        final bool isBusy = state.isBusy;
        final bool isLoading = state.status == enStatus.loading;
        final bool isAdding = state.addStatus == enStatus.loading;
        return ProfilePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Office hours", style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              if (state.status == enStatus.failure)
                RetryView(
                  message: state.errorMessage ?? "Failed to load office hours",
                  onRetry: () =>
                      context.read<OfficeHoursBloc>().add(LoadOfficeHours()),
                )
              else if (isLoading)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CircularProgressIndicator(
                      color: color.onPrimaryContainer,
                    ),
                  ),
                )
              else if (officeHours.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.schedule_outlined,
                        size: 36,
                        color: color.onSurfaceVariant.withValues(alpha: 0.65),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "No office hours yet",
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                )
              else
                ...officeHours.map(
                  (officeHour) => OfficeHourCard(
                    day: officeHour.day,
                    startTime: officeHour.startTime,
                    endTime: officeHour.endTime,
                    onEdit: isBusy
                        ? null
                        : () => _editOfficeHour(context, officeHour),
                    onDelete: isBusy
                        ? null
                        : () => _deleteOfficeHour(context, officeHour),
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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
                  icon: isAdding
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: color.onPrimary,
                          ),
                        )
                      : const Icon(Icons.add),
                  label: const Text("Add office hour"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
