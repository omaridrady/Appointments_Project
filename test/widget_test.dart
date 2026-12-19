import 'package:appointments_projects_app/Helpers/Navigation/custom_nav_bar.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/appointment_screen.dart';
import 'package:appointments_projects_app/Helpers/Navigation/pages_navigator.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Navigator passes the signed-in user to appointments', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PagesNavigator(
          userType: enUserType.student,
          userId: "test-student-01",
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(CustomNavBar),
        matching: find.byIcon(Icons.calendar_month),
      ),
    );
    await tester.pumpAndSettle();

    final appointments = tester.widget<AppointmentScreen>(
      find.byType(AppointmentScreen),
    );
    expect(appointments.userType, enUserType.student);
    expect(appointments.userId, 'test-student-01');
  });
}
