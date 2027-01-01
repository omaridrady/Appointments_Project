import 'package:appointments_projects_app/models/dto_skill.dart';

abstract class SkillsEvent {}

class LoadSkills extends SkillsEvent {}

class SearchSkills extends SkillsEvent {
  final String name;
  SearchSkills({required this.name});
}

class AddSkill extends SkillsEvent {
  final DtoSkill skill;
  AddSkill({required this.skill});
}

class RemoveSkill extends SkillsEvent {
  final int id;
  RemoveSkill({required this.id});
}
