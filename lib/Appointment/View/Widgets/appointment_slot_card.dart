import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';

class AppointmentSlotCard extends StatelessWidget {
  final DtoAppointmentSlot slot;
  final bool isSelected;
  final VoidCallback? onTap;

  const AppointmentSlotCard({
    super.key,
    required this.slot,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);

    final canSelect = slot.status == SlotStatus.available;
    final selected = isSelected && canSelect;

    final background = selected
        ? color.primary
        : canSelect
        ? color.surfaceContainer
        : const Color(0xFFEBEFF5);

    final foreground = selected
        ? color.onPrimary
        : canSelect
        ? color.onSurface
        : color.onSurfaceVariant;

    final time = localizations
        .formatTimeOfDay(TimeOfDay.fromDateTime(slot.startTime))
        .toLowerCase();

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: canSelect && !selected
          ? const BorderSide(color: Color(0xFFB1B5BD))
          : BorderSide.none,
    );

    return Semantics(
      label: "$time, ${slot.status.name}",
      selected: selected,
      button: true,
      enabled: canSelect,
      child: Material(
        color: background,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: shape,
          onTap: canSelect ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              child: Center(
                child: Text(
                  time,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    decoration: canSelect
                        ? TextDecoration.none
                        : TextDecoration.lineThrough,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
