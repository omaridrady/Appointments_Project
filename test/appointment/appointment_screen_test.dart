import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Helpers/Theme/app_theme.dart';
import 'package:appointments_projects_app/Appointment/View/Screens/appointment_screen.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/appointment_card.dart';

void main() {
  testWidgets('Loads appointments automatically on first launch', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.only(top: 10, right: 16, left: 16),
            child: AppointmentScreen(
              userType: enUserType.student,
              userId: "mock-student-01",
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    // Verify loading indicator
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Allow the service to finish loading
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    // Verify loading has finished
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Verify appointments are displayed
    expect(find.byType(AppointmentCard), findsWidgets);

    expect(tester.takeException(), isNull);
  });
}
