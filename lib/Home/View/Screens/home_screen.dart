import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hey, Omar "),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [


          AppointmentCard(name: "Eman"),
        ],
      ),
    );
  }
}
