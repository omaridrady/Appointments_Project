import 'package:appointments_projects_app/Profile/Bloc/Prof/profile_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Prof/profile_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Prof/profile_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/add_office_hour_dialog.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hour_card.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OfficeHoursContainer extends StatelessWidget {
  const OfficeHoursContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        List<DtoOfficeHour> officeHours = state.officeHours;
        return Card(
          color: Theme.of(context).colorScheme.onPrimary,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(

              children: [
                state.isOfficeHourLoading
                    ? CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      )
                    : officeHours.isEmpty
                    ? Text("No office hours yet")
                    : Column(
                        children: [
                          ...List.generate(officeHours.length, (index) {
                            return OfficeHourCard(
                              day: officeHours[index].day,
                              startTime: officeHours[index].startTime,
                              endTime: officeHours[index].endTime,
                              slotDuration: 10,
                            );
                          }),
                        ],
                      ),
                SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.isAddLoading? null : () async {
                      final bloc = context.read<ProfileBloc>();
                      final DtoOfficeHour? officeHour = await showDialog<DtoOfficeHour>(
                        context: context,
                        builder: (e) => AddOfficeHourDialog(),
                      );
                      if(officeHour != null){
                        bloc.add(AddOfficeHour(officeHour: officeHour));
                      }
                    },
                    child: state.isAddLoading
                        ? CircularProgressIndicator(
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
