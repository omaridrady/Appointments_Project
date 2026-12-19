class MockProjectTeam {
  final String id;
  final String name;
  final String courseName;
  final String professorId;
  final List<String> studentIds;

  const MockProjectTeam({
    required this.id,
    required this.name,
    required this.courseName,
    required this.professorId,
    required this.studentIds,
  });
}

class ProjectTeamMockData {
  static const List<MockProjectTeam> _teams = [
    MockProjectTeam(
      id: "mock-team-01",
      name: "Software Team",
      courseName: "Advanced Software Engineering",
      professorId: "P001",
      studentIds: ["mock-student-01", "mock-student-02"],
    ),
    MockProjectTeam(
      id: "mock-team-02",
      name: "Graduation Team",
      courseName: "Graduation Project",
      professorId: "P003",
      studentIds: ["mock-student-01"],
    ),
  ];

  static List<MockProjectTeam> getTeamsForStudent({
    required String userId,
    required String professorId,
  }) {
    return _teams
        .where(
          (team) =>
              team.professorId == professorId &&
              team.studentIds.contains(userId),
        )
        .toList();
  }

  static MockProjectTeam? getTeamById(String? teamId) {
    for (final team in _teams) {
      if (team.id == teamId) {
        return team;
      }
    }

    return null;
  }
}
