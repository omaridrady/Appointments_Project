import 'package:appointments_projects_app/models/dto_office_hour.dart';

abstract class OfficeHoursEvent {}

class LoadOfficeHours extends OfficeHoursEvent {}

class AddOfficeHour extends OfficeHoursEvent {
  final DtoOfficeHour officeHour;
  AddOfficeHour({required this.officeHour});
}

class EditOfficeHour extends OfficeHoursEvent {
  final DtoOfficeHour officeHour;
  EditOfficeHour({required this.officeHour});
}

class DeleteOfficeHour extends OfficeHoursEvent {
  final int id;
  DeleteOfficeHour({required this.id});
}
