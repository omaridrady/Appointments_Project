class DtoTeamMember {
  final String studentId;
  final String name;

  const DtoTeamMember({required this.studentId, required this.name});

  factory DtoTeamMember.fromJson(Map<String, dynamic> json) =>
      DtoTeamMember(studentId: json["studentId"], name: json["name"]);

  Map<String, dynamic> toJson() => {"studentId": studentId, "name": name};
}
