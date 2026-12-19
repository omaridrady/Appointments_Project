import 'package:appointments_projects_app/models/dto_office_hour.dart';

abstract class OfficeHoursEvent {}

class LoadOfficeHours extends OfficeHoursEvent {}

class AddOfficeHour extends OfficeHoursEvent {
  final DtoOfficeHour officeHour;
  AddOfficeHour({required this.officeHour});
}
