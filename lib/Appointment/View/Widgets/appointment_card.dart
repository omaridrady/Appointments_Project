import 'package:appointments_projects_app/Helpers/Theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppointmentCard extends StatelessWidget {
  final String name;
  AppointmentCard({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.cardsColor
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
                      color: Theme.of(context).colorScheme.primaryContainer
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        name[0],
                        style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Dr. ${name}",style: Theme.of(context).textTheme.bodyMedium,),
                      Text("Mobile App Development",style: Theme.of(context).textTheme.bodySmall,),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text("Sun 16 Nov 10:20 am",style: Theme.of(context).textTheme.titleMedium,),
              Row(
                children: [
                  Icon(Icons.pin_drop_outlined),
                  SizedBox(width: 5),
                  Text("Office 2nd floor",style: Theme.of(context).textTheme.bodySmall,),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
