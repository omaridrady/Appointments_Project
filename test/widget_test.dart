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

    final view = tester.widget<PageView>(find.byType(PageView));
    final pages = view.childrenDelegate as SliverChildListDelegate;
    final appointments = pages.children[1] as AppointmentScreen;
    expect(appointments.userType, enUserType.student);
    expect(appointments.userId, 'test-student-01');
  });
}
