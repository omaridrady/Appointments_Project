abstract class ProfessorProjectEvent {}

class LoadProfessorProjectCourses extends ProfessorProjectEvent {}

class SelectProjectCourse extends ProfessorProjectEvent {
  final int courseId;

  SelectProjectCourse({required this.courseId});
}

class SaveProjectSettings extends ProfessorProjectEvent {
  final int courseId;
  final int? projectId;
  final int minSize;
  final int maxSize;

  SaveProjectSettings({
    required this.courseId,
    this.projectId,
    required this.minSize,
    required this.maxSize,
  });
}

class SaveProjectMilestone extends ProfessorProjectEvent {
  final int projectId;
  final int? milestoneId;
  final String name;
  final String description;
  final DateTime deadLine;

  SaveProjectMilestone({
    required this.projectId,
    this.milestoneId,
    required this.name,
    required this.description,
    required this.deadLine,
  });
}

class DeleteProjectMilestone extends ProfessorProjectEvent {
  final int projectId;
  final int milestoneId;

  DeleteProjectMilestone({required this.projectId, required this.milestoneId});
}
