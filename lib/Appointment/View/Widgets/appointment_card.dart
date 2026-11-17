import 'package:flutter/material.dart';

class AppointmentCard extends StatelessWidget {
  final String name;
  AppointmentCard({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.surfaceContainer
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: color.primaryContainer
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        name[0],
                        style: TextStyle(color: color.onPrimaryContainer),
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Dr. ${name}",style: text.bodyMedium,),
                      Text("Mobile App Development",style: text.bodySmall,),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text("Sun 16 Nov 10:20 am",style: text.titleMedium,),
              Row(
                children: [
                  Icon(Icons.pin_drop_outlined),
                  SizedBox(width: 5),
                  Text("Office 2nd floor",style: text.bodySmall,),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
