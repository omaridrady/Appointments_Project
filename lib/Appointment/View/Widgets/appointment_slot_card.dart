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

    final (background, foreground, label) = switch (slot.status) {
      SlotStatus.available => (
        color.primaryContainer,
        color.onPrimaryContainer,
        "Available",
      ),
      SlotStatus.taken => (
        color.surfaceContainerHighest,
        color.onSurfaceVariant,
        "Taken",
      ),
      SlotStatus.blocked => (
        color.errorContainer,
        color.onErrorContainer,
        "Blocked",
      ),
    };

    final canSelect = slot.status == SlotStatus.available;
    final selected = isSelected && canSelect;

    final displayColor = selected ? color.onPrimary : foreground;

    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(slot.startTime),
    );

    final duration = slot.endTime.difference(slot.startTime).inMinutes;

    return Material(
      color: selected ? color.primary : background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: canSelect ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Text(
                time,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: displayColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "$duration min",
                style: TextStyle(color: displayColor, fontSize: 12),
              ),
              Text(
                selected ? "Selected" : label,
                style: TextStyle(color: displayColor, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
