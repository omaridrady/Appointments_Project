class DtoCreateProject {
  final int minStudentNumber;
  final int maxStudentNumber;

  const DtoCreateProject({
    required this.minStudentNumber,
    required this.maxStudentNumber,
  });

  Map<String, dynamic> toJson() => {
    "minStudentNumber": minStudentNumber,
    "maxStudentNumber": maxStudentNumber,
  };
}
