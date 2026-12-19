import 'package:appointments_projects_app/Profile/View/Widgets/student_skills_card.dart';
import 'package:image_picker/image_picker.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_settings_card.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/office_hours_container.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/blocked_dates_container.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/slot_duration_card.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_info_card.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';

class ProfileScreen extends StatelessWidget {
  final List<String>? skills;
  final Future<void> Function(String)? onSkillAdded;
  final Future<void> Function(String)? onSkillRemoved;
  final Future<void> Function()? onLogout;
  final enUserType userType;
  final String? displayName;
  final String? department;
  final String? photoUrl;
  final ImageProvider<Object>? photoImage;
  final Future<void> Function(XFile)? onPhotoChanged;
  final String? bio;
  final String? officeLocation;
  final Future<void> Function(String)? onBioChanged;
  final Future<void> Function(String)? onOfficeLocationChanged;
  final int? slotDuration;
  final Future<void> Function(int)? onSlotDurationChanged;
  final Future<void> Function(DtoOfficeHour)? onOfficeHourEdited;
  final Future<void> Function(DtoOfficeHour)? onOfficeHourDeleted;
  final enEducationalLevel? educationLevel;

  const ProfileScreen({
    super.key,
    this.skills,
    this.onSkillAdded,
    this.onSkillRemoved,
    this.onLogout,
    this.userType = enUserType.professor,
    this.displayName,
    this.department,
    this.photoUrl,
    this.photoImage,
    this.onPhotoChanged,
    this.bio,
    this.officeLocation,
    this.onBioChanged,
    this.onOfficeLocationChanged,
    this.slotDuration,
    this.onSlotDurationChanged,
    this.onOfficeHourEdited,
    this.onOfficeHourDeleted,
    this.educationLevel,
  });

  void _showError(BuildContext context, String? message) {
    if (message != null) AppSnackBar.error(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final isProfessor = userType == enUserType.professor;
    final content = SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        children: [
          ProfileInfoCard(
            userType: userType,
            name: displayName,
            department: department,
            photoUrl: photoUrl,
            photoImage: photoImage,
            onPhotoChanged: onPhotoChanged,
            bio: bio,
            officeLocation: officeLocation,
            onBioChanged: onBioChanged,
            onOfficeLocationChanged: onOfficeLocationChanged,
            educationLevel: educationLevel,
          ),
          if (userType == enUserType.student)
            StudentSkillsCard(
              skills: skills,
              onSkillAdded: onSkillAdded,
              onSkillRemoved: onSkillRemoved,
            ),
          if (isProfessor) ...[
            SlotDurationCard(
              slotDuration: slotDuration,
              onChanged: onSlotDurationChanged,
            ),
            OfficeHoursContainer(
              slotDuration: slotDuration,
              onEdit: onOfficeHourEdited,
              onDelete: onOfficeHourDeleted,
            ),
            // Reads and changes its data through BlockedDatesBloc.
            const BlockedDatesContainer(),
          ],
          ProfileSettingsCard(onLogout: onLogout),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      // Only professors have these blocs (see login_screen.dart). Each listener
      // only reacts to its own bloc, so the errors never mix.
      body: isProfessor
          ? MultiBlocListener(
              listeners: [
                BlocListener<OfficeHoursBloc, OfficeHoursState>(
                  listenWhen: (prev, current) =>
                      prev.status != current.status &&
                      current.status == enStatus.failure,
                  listener: (context, state) =>
                      _showError(context, state.errorMessage),
                ),
                BlocListener<BlockedDatesBloc, BlockedDatesState>(
                  listenWhen: (prev, current) =>
                      prev.status != current.status &&
                      current.status == enStatus.failure,
                  listener: (context, state) =>
                      _showError(context, state.errorMessage),
                ),
              ],
              child: content,
            )
          : content,
    );
  }
}
