import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/add_office_hour_dialog.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hour_card.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OfficeHoursContainer extends StatelessWidget {
  const OfficeHoursContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OfficeHoursBloc, OfficeHoursState>(
      builder: (context, state) {
        final bool isLoading = state.status == enStatus.loading;
        return Card(
          color: Theme.of(context).colorScheme.onPrimary,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(

              children: [
                // One status for load and add: show the big spinner only while
                // there is nothing to show yet, so adding keeps the list visible.
                isLoading
                    ? CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      )
                    : state.officeHours.isEmpty
                    ? Text("No office hours yet")
                    : Column(
                        children: [
                          ...List.generate(state.officeHours.length, (index) {
                            return OfficeHourCard(
                              day: state.officeHours[index].day,
                              startTime: state.officeHours[index].startTime,
                              endTime: state.officeHours[index].endTime,
                              slotDuration: 10,
                            );
                          }),
                        ],
                      ),
                SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading? null : () async {
                      final bloc = context.read<OfficeHoursBloc>();
                      final DtoOfficeHour? officeHour = await showDialog<DtoOfficeHour>(
                        context: context,
                        builder: (e) => AddOfficeHourDialog(),
                      );
                      if(officeHour != null){
                        bloc.add(AddOfficeHour(officeHour: officeHour));
                      }
                    },
                    child: isLoading
                        ? CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        )
                        : Text("+ Add office hour"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
