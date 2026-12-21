import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_bloc.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/professor_search_container.dart';

class NewAppointmentScreen extends StatelessWidget {
  final String userId;

  const NewAppointmentScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return BlocProvider(
      // Nothing is loaded at the start; the list comes from the search.
      create: (context) => ProfessorBloc(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text("New appointment"),
          backgroundColor: backgroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ProfessorSearchContainer(userId: userId),
          ),
        ),
      ),
    );
  }
}
