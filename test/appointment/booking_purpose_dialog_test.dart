import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/View/Widgets/booking_purpose_dialog.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/models/user_type.dart';

void main() {
  testWidgets('Purpose required, Other allows an empty note', (tester) async {
    BookingDetails? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showBookingPurposeDialog(
                  context,
                  professor: DtoProf(
                    id: "P001",
                    name: "Dr. Amjad Hudaib",
                    slotDuration: 10,
                    officeLocation: "CIS Faculty Offices",
                  ),
                  userId: "mock-student-01",
                  userType: enUserType.student,
                  slot: DtoAppointmentSlot(
                    startTime: DateTime(2026, 12, 22, 11),
                    endTime: DateTime(2026, 12, 22, 11, 10),
                    status: SlotStatus.available,
                  ),
                );
              },
              child: const Text("Open"),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text("Open"));
    await tester.pumpAndSettle();

    final confirm = find.widgetWithText(FilledButton, "Confirm booking");

    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    final meetingType = find.byType(DropdownButtonFormField<MeetingType>);

    await tester.ensureVisible(meetingType);
    await tester.tap(meetingType);
    await tester.pumpAndSettle();

    await tester.tap(find.text("General meeting").last);
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    final purpose = find.byType(DropdownButtonFormField<BookingPurpose>);

    await tester.ensureVisible(purpose);
    await tester.tap(purpose);
    await tester.pumpAndSettle();

    await tester.tap(find.text("Other").last);
    await tester.pumpAndSettle();

    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(result?.meetingType, MeetingType.general);
    expect(result?.teamId, isNull);
    expect(result?.purpose, BookingPurpose.other);
    expect(result?.note, isNull);
  });
}
