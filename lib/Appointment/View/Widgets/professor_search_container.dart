import 'dart:async';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/app_search_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_state.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/book_office_hours_screen.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/professor_card.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';

/// The search field and the professors it finds.
class ProfessorSearchContainer extends StatefulWidget {
  final String userId;

  const ProfessorSearchContainer({super.key, required this.userId});

  @override
  State<ProfessorSearchContainer> createState() =>
      _ProfessorSearchContainerState();
}

class _ProfessorSearchContainerState extends State<ProfessorSearchContainer> {
  String searchQuery = "";
  final _searchController = TextEditingController();

  // Waits until the user stops typing for a moment before calling the API,
  // so typing "ahmad" sends 1 request instead of 5.
  Timer? _debounce;

  void _onSearchChanged(String value) {
    setState(() => searchQuery = value);

    _debounce?.cancel();

    final name = value.trim();
    if (name.isEmpty) return;

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<ProfessorBloc>().add(GetProfessorByName(name: name));
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        AppSearchField(
          controller: _searchController,
          hintText: "Search professors",
          autofocus: true,
          onChanged: _onSearchChanged,
        ),
        const SizedBox(height: 16),

        Expanded(
          child: BlocBuilder<ProfessorBloc, ProfessorState>(
            builder: (context, state) {
              final name = searchQuery.trim();

              // Nothing typed yet (or the text was cleared)
              if (name.isEmpty) {
                return const SizedBox.shrink();
              }

              // Error state
              if (state.status == enStatus.failure) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? "Failed to search professors"),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          context.read<ProfessorBloc>().add(
                            GetProfessorByName(name: name),
                          );
                        },
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                );
              }

              // Waiting for the first results (the debounce or the
              // request is still running)
              if (state.status != enStatus.success &&
                  state.professors.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final visibleProfessors = state.professors;

              // Empty state
              if (state.status == enStatus.success &&
                  visibleProfessors.isEmpty) {
                return const Center(child: Text("No professors found"));
              }

              // Success state
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text("Search results", style: text.titleMedium),
                      ),
                      Text(
                        "${visibleProfessors.length} "
                        "${visibleProfessors.length == 1 ? 'professor' : 'professors'}",
                        style: text.bodySmall,
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: visibleProfessors.length,
                      itemBuilder: (context, index) {
                        final professor = visibleProfessors[index];

                        return ProfessorCard(
                          professor: professor,
                          onTap: () {
                            // Pass the AppointmentBloc on to the
                            // booking screen (pushed screens don't
                            // see the providers from login).
                            final appointmentBloc = context
                                .read<AppointmentBloc>();

                            // After booking, the booking screen goes
                            // back to the first page by itself
                            // (popUntil), so nothing to wait for here.
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: appointmentBloc,
                                  child: BookOfficeHoursScreen(
                                    professor: professor,
                                    userId: widget.userId,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
