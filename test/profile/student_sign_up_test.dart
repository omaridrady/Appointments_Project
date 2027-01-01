import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/student_register_screen.dart';
import 'package:appointments_projects_app/models/dto_student.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('The student is not asked for the GPA', (tester) async {
    await pumpScreen(
      tester,
      BlocProvider(
        create: (_) => AuthBloc(userType: enUserType.student),
        child: const StudentRegisterScreen(),
      ),
    );
    expect(find.text("EDUCATION LEVEL"), findsOneWidget);
    expect(find.text("GPA"), findsNothing);
  });

  test('The GPA is not sent when signing up', () {
    final student = DtoStudent(
      name: "Lina",
      educationLevel: enEducationalLevel.Bachelor,
    );
    expect(student.toJson().containsKey("gpa"), isFalse);
  });
}
