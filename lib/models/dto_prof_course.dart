class DtoProfCourse {
  final int courseId;
  final String courseName;

  const DtoProfCourse({required this.courseId, required this.courseName});

  factory DtoProfCourse.fromJson(Map<String, dynamic> json) {
    return DtoProfCourse(
      courseId: json["courseId"],
      courseName: json["courseName"],
    );
  }

  Map<String, dynamic> toJson() => {
    "courseId": courseId,
    "courseName": courseName,
  };
}
