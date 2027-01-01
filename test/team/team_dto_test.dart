import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_create_team_request.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';

void main() {
  test('Student project supports a student without a team', () {
    final project = DtoStudentProject.fromJson({
      "projectId": 1,
      "courseId": 2,
      "courseName": "Mobile Development",
      "profName": "Dr. Ahmad",
      "profId": "prof-1",
      "minStudentNumber": 2,
      "maxStudentNumber": 4,
      "teamId": null,
    });

    expect(project.projectId, 1);
    expect(project.courseId, 2);
    expect(project.minStudentNumber, 2);
    expect(project.maxStudentNumber, 4);
    expect(project.teamId, isNull);
  });

  test('Create team request sends only the message', () {
    final request = DtoCreateTeamRequest(message: "Looking for a team");

    expect(request.toJson(), {"message": "Looking for a team"});
  });

  test('Team request parses the student and skills', () {
    final request = DtoTeamRequest.fromJson({
      "id": 1,
      "message": "Looking for a team",
      "createdAt": "2026-12-28T12:00:00",
      "student": {
        "id": "student-1",
        "name": "Test Student",
        "skills": [
          {"id": 1, "name": "Flutter"},
        ],
      },
    });

    expect(request.id, 1);
    expect(request.student.id, "student-1");
    expect(request.student.skills.length, 1);
    expect(request.student.skills.first.name, "Flutter");
  });
}
