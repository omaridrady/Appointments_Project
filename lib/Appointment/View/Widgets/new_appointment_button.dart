import 'package:flutter/material.dart';

class NewAppointmentButton extends StatelessWidget {
  const NewAppointmentButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24)
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.add, color: Theme.of(context).colorScheme.surface),
            Text("New appointment"),
          ],
        ),
      ),
    );
  }
}
