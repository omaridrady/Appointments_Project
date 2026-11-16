import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';
import 'package:flutter/material.dart';

class AppointmentScreen extends StatelessWidget {
  AppointmentScreen({super.key});
  final List<String> names = ["Eman", "Amjad", "Maryam"];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Appointments",),
      ),
      body: ListView.builder(
        itemCount: names.length,
        itemBuilder: (context, index) => AppointmentCard(name: names[index]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        elevation: 0,
        icon: Icon(Icons.add) ,
        label: Text("New Appointment"),
      ),
      floatingActionButtonLocation:FloatingActionButtonLocation.endFloat,
    );
  }
}
