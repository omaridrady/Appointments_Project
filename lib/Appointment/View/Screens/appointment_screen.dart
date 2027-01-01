import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_filter_bar.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointments_list.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/new_appointment_screen.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/models/user_type.dart';

// The AppointmentBloc is created once after login (login_screen.dart),
// so this screen only reads it; it doesn't create its own.
class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  late final enUserType userType;
  late AppointmentFilter selectedFilter;

  @override
  void initState() {
    super.initState();

    userType = context.read<SettingsBloc>().state.userType!;
    selectedFilter = userType == enUserType.professor
        ? AppointmentFilter.today
        : AppointmentFilter.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final isProfessor = userType == enUserType.professor;

    return Scaffold(
      appBar: AppBar(title: const Text("Appointments")),

      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppointmentFilterBar(
              selectedFilter: selectedFilter,
              showToday: isProfessor,
              onSelected: (filter) => setState(() => selectedFilter = filter),
            ),

            // Appointments list
            Expanded(
              child: BlocConsumer<AppointmentBloc, AppointmentState>(
                // A failure while the list is already shown (e.g. a reload
                // failed) shows a snack bar and keeps the list.
                // Only while this screen is on top: the booking screen shares
                // this bloc and shows its own errors.
                listenWhen: (previous, current) =>
                    previous.appointmentStatus != current.appointmentStatus &&
                    current.appointmentStatus == enStatus.failure &&
                    current.appointments.isNotEmpty &&
                    (ModalRoute.of(context)?.isCurrent ?? true),

                listener: (context, state) {
                  AppSnackBar.error(
                    context,
                    state.errorMessage ?? "Something went wrong",
                  );
                },

                builder: (context, state) {
                  final isEmpty = state.appointments.isEmpty;

                  // Nothing loaded yet: big spinner.
                  if (isEmpty &&
                      (state.appointmentStatus == enStatus.initial ||
                          state.appointmentStatus == enStatus.loading)) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Loading failed and there is nothing to show: error + retry.
                  if (isEmpty && state.appointmentStatus == enStatus.failure) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage ?? "Failed to load appointments",
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              context.read<AppointmentBloc>().add(
                                LoadAppointments(),
                              );
                            },
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    );
                  }

                  final visibleAppointments = selectedFilter.apply(
                    state.appointments,
                  );

                  if (visibleAppointments.isEmpty) {
                    return Center(
                      child: EmptyView(
                        icon: Icons.event_busy_outlined,
                        message: switch (selectedFilter) {
                          AppointmentFilter.today => "No appointments today",
                          AppointmentFilter.upcoming =>
                            "No upcoming appointments",
                          AppointmentFilter.past => "No past appointments",
                          AppointmentFilter.cancelled =>
                            "No cancelled appointments",
                        },
                      ),
                    );
                  }

                  return AppointmentsList(
                    key: ValueKey(selectedFilter),
                    appointments: visibleAppointments,
                    isProfessor: isProfessor,
                    isBusy: state.appointmentStatus == enStatus.loading,
                    groupByWeek: selectedFilter == AppointmentFilter.upcoming,
                  );
                },
              ),
            ),

            // New appointment button
            if (!isProfessor)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FloatingActionButton.extended(
                      onPressed: () {
                        final appointmentBloc = context.read<AppointmentBloc>();

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: appointmentBloc,
                              child: const NewAppointmentScreen(),
                            ),
                          ),
                        );
                      },
                      elevation: 0,
                      icon: const Icon(Icons.add),
                      label: const Text("New appointment"),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
