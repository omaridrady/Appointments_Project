class DtoStudentProject {
  final int projectId;
  final int courseId;
  final String courseName;
  final String profName;
  final int minStudentNumber;
  final int maxStudentNumber;
  final int? teamId;
  final String? profId;

  DtoStudentProject({
    required this.projectId,
    required this.courseId,
    required this.courseName,
    required this.profName,
    required this.minStudentNumber,
    required this.maxStudentNumber,
    this.teamId,
    this.profId,
  });

  factory DtoStudentProject.fromJson(Map<String, dynamic> json) =>
      DtoStudentProject(
        projectId: json["projectId"],
        courseId: json["courseId"],
        courseName: json["courseName"],
        profName: json["profName"],
        minStudentNumber: json["minStudentNumber"],
        maxStudentNumber: json["maxStudentNumber"],
        teamId: json["teamId"],
        profId: json["profId"],
      );

  Map<String, dynamic> toJson() => {
    "projectId": projectId,
    "courseId": courseId,
    "courseName": courseName,
    "profName": profName,
    "minStudentNumber": minStudentNumber,
    "maxStudentNumber": maxStudentNumber,
    "teamId": teamId,
    if (profId != null) "profId": profId,
  };
}
