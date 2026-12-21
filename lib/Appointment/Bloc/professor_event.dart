abstract class ProfessorEvent {}

class LoadProfessors extends ProfessorEvent {}

class GetProfessorByName extends ProfessorEvent {
  final String name;
  GetProfessorByName({required this.name});
}
