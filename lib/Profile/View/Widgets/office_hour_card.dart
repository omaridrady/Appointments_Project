import 'package:flutter/material.dart';

class OfficeHourCard extends StatelessWidget {
  final int day;
  final String startTime;
  final String endTime;
  final int slotDuration;
  const OfficeHourCard({
    super.key,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.slotDuration,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.surfaceContainer,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(

            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: color.primaryContainer,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    _getDayString(day),
                    style: TextStyle(color: color.onPrimaryContainer),
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${startTime.substring(0, 5)} - ${endTime.substring(0, 5)}",
                      style: text.bodyMedium,
                    ),
                    Text("$slotDuration min slots", style: text.bodySmall),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.edit_outlined,
                  color: color.onPrimaryContainer,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.delete_outline_rounded, color: color.error),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDayString(int day) {
    List<String> days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    return days[day];
  }
}
