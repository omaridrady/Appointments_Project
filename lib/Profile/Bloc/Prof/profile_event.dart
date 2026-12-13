import 'package:appointments_projects_app/models/dto_office_hour.dart';

abstract class ProfileEvent {}

class LoadOfficeHours extends ProfileEvent{}

class AddOfficeHour extends ProfileEvent{
  final DtoOfficeHour officeHour;
  AddOfficeHour({required this.officeHour});
}