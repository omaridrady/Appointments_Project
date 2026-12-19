import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';

class ProfessorCard extends StatelessWidget {
  final DtoProf professor;
  final VoidCallback onTap;

  const ProfessorCard({
    super.key,
    required this.professor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);

    final initials = professor.name
        .replaceFirst('Dr. ', '')
        .split(' ')
        .where((name) => name.isNotEmpty)
        .take(2)
        .map((name) => name[0].toUpperCase())
        .join();

    final nextSlot = professor.nextFreeSlot?.toLocal();

    final hasAvailableSlot =
        nextSlot != null && !nextSlot.isBefore(DateTime.now());

    final String availability;

    if (hasAvailableSlot) {
      final date = localizations.formatMediumDate(nextSlot);

      final time = localizations.formatTimeOfDay(
        TimeOfDay.fromDateTime(nextSlot),
      );

      availability = "Next free: $date · $time";
    } else {
      availability = "No free slots found";
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: color.surfaceContainer,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.primaryContainer,
                    foregroundColor: color.onPrimaryContainer,
                    child: Text(initials),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(professor.name, style: text.bodyMedium),

                        const SizedBox(height: 4),

                        Text(
                          "${professor.department} · "
                          "${professor.officeLocation}",
                          style: text.bodySmall,
                        ),

                        const SizedBox(height: 6),

                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 16,
                              color: color.onSurfaceVariant,
                            ),

                            const SizedBox(width: 5),

                            Expanded(
                              child: Text(availability, style: text.bodySmall),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 5),

                  Icon(Icons.chevron_right, color: color.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
