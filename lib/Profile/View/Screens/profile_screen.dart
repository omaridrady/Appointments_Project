import 'package:appointments_projects_app/Profile/Bloc/Prof/profile_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Prof/profile_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hours_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      body: BlocListener<ProfileBloc, ProfileState>(
        listenWhen: (prev, current) =>
            prev.errorMessage != current.errorMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Theme.of(context).colorScheme.error,
                duration: Duration(seconds: 4),
              ),
            );
          }
        },
        child: Column(children: [OfficeHoursContainer()]),
      ),
    );
  }
}
