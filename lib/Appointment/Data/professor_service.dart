import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/Appointment/Data/professor_mock_data.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';

class ProfessorService {
  static Future<List<DtoProf>> getProfessors() async {
    await Future.delayed(const Duration(milliseconds: 800));

    final professors = ProfessorMockData.getProfessors();

    return Future.wait(
      professors.map((professor) async {
        final nextSlot = await AppointmentSlotService.getNextAvailableSlot(
          professorId: professor.id,
          slotDuration: professor.slotDuration,
        );

        return professor.withNextFreeSlot(nextSlot);
      }),
    );
  }
}
