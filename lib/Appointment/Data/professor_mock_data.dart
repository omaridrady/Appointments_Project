import 'package:appointments_projects_app/models/dto_prof.dart';

class ProfessorMockData {
  static List<DtoProf> getProfessors() {
    return [
      DtoProf(
        id: "P001",
        name: "Dr. Amjad Hudaib",
        department: "Computer Information Systems",
        slotDuration: 10,
        officeLocation: "CIS Faculty Offices",
        courses: ["Software Engineering", "Advanced Software Engineering"],
      ),
      DtoProf(
        id: "P002",
        name: "Dr. Hamad Al-Sawalqah",
        department: "Computer Information Systems",
        slotDuration: 10,
        officeLocation: "CIS Faculty Offices",
        courses: ["Systems Analysis and Design", "Software Engineering"],
      ),
      DtoProf(
        id: "P003",
        name: "Dr. Abdelbaset Assaf",
        department: "Computer Information Systems",
        slotDuration: 20,
        officeLocation: "CIS Faculty Offices",
        courses: ["Mobile Development Frameworks", "Graduation Project"],
        isMySupervisor: true,
      ),
      DtoProf(
        id: "P004",
        name: "Dr. Bashar Al-Shboul",
        department: "Artificial Intelligence",
        slotDuration: 15,
        officeLocation: "IT Faculty Offices",
        courses: ["Cloud Computing"],
      ),
      DtoProf(
        id: "P005",
        name: "Dr. Tahani Alkhatib",
        department: "Computer Information Systems",
        slotDuration: 15,
        officeLocation: "CIS Faculty Offices",
        courses: ["Multimedia"],
      ),
      DtoProf(
        id: "P006",
        name: "Dr. Ansar Khoury",
        department: "Computer Science",
        slotDuration: 20,
        officeLocation: "CS Faculty Offices",
        courses: [],
      ),
    ];
  }
}
