import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';

/// The professor at the top of the booking screen.
class BookingProfessorCard extends StatelessWidget {
  final DtoProf professor;

  const BookingProfessorCard({super.key, required this.professor});

  String _initials(String name) {
    final cleanName = name
        .replaceFirst(RegExp(r'^\s*Dr\.?\s+', caseSensitive: false), '')
        .trim();
    if (cleanName.isEmpty) return "?";
    final parts = cleanName.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return "${parts.first[0]}${parts.last[0]}".toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hasLocation = professor.officeLocation.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.primaryContainer,
            foregroundColor: color.onPrimaryContainer,
            child: Text(
              _initials(professor.name),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  professor.name,
                  style: text.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      hasLocation ? Icons.location_on_outlined : Icons.schedule,
                      size: 16,
                      color: color.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        hasLocation
                            ? "${professor.officeLocation} · ${professor.slotDuration} min slots"
                            : "${professor.slotDuration} min slots",
                        style: text.bodySmall?.copyWith(
                          color: color.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
