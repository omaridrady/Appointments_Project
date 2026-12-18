import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_state.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/professor_card.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/book_office_hours_screen.dart';

class NewAppointmentScreen extends StatelessWidget {
  final enUserType userType;
  final String userId;

  const NewAppointmentScreen({
    super.key,
    required this.userType,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfessorBloc()..add(LoadProfessors()),
      child: _NewAppointmentView(userType: userType, userId: userId),
    );
  }
}

class _NewAppointmentView extends StatefulWidget {
  final enUserType userType;
  final String userId;

  const _NewAppointmentView({required this.userType, required this.userId});

  @override
  State<_NewAppointmentView> createState() => _NewAppointmentViewState();
}

class _NewAppointmentViewState extends State<_NewAppointmentView> {
  String searchQuery = "";

  List<DtoProf> searchProfessors(List<DtoProf> professors) {
    final query = searchQuery.trim().toLowerCase();

    return professors.where((professor) {
      return professor.name.toLowerCase().contains(query) ||
          professor.department.toLowerCase().contains(query) ||
          professor.courses.any(
            (course) => course.toLowerCase().contains(query),
          );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    final text = Theme.of(context).textTheme;

    return Scaffold(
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

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: "Name, department or course",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: BlocBuilder<ProfessorBloc, ProfessorState>(
                  builder: (context, state) {
                    // Error state
                    if (state.errorMessage != null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.errorMessage!),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () {
                                context.read<ProfessorBloc>().add(
                                  LoadProfessors(),
                                );
                              },
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                      );
                    }

                    // Loading state
                    if (state.isLoading || !state.isSuccess) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final visibleProfessors = searchProfessors(
                      state.professors,
                    );

                    // Empty state
                    if (visibleProfessors.isEmpty) {
                      return const Center(child: Text("No professors found"));
                    }

                    // Success state
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                searchQuery.trim().isEmpty
                                    ? "All professors"
                                    : "Search results",
                                style: text.titleMedium,
                              ),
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
                                onTap: () async {
                                  final booked = await Navigator.of(context)
                                      .push<bool>(
                                        MaterialPageRoute(
                                          builder: (_) => BookOfficeHoursScreen(
                                            professor: professor,
                                            userType: widget.userType,
                                            userId: widget.userId,
                                          ),
                                        ),
                                      );

                                  if (!context.mounted || booked != true) {
                                    return;
                                  }
                                  Navigator.of(context).pop(true);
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
          ),
        ),
      ),
    );
  }
}
