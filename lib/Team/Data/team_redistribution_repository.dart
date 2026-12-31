import 'package:appointments_projects_app/models/dto_prof_team.dart';

abstract class TeamRedistributionRepository {
  Future<List<DtoProfTeam>> redistributeAll({
    required int courseId,
    required String profId,
    required int teamSize,
  });
}
