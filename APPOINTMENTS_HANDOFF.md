# Appointments module — handoff

**Scope:** Flutter / Dart appointments prototype with in-memory mock data.
**Verification:** 18 December 2026; Flutter 3.41.6. The developer's latest local run reported 59 passing tests and no analyzer issues in the Appointment module and appointment-related professor model.

## 1. Implemented functionality

The following requirements refer to Project_Requirements.docx. They are implemented at the mock-data level; this is not a claim of production/backend acceptance.

| Requirement | Implementation |
| --- | --- |
| FR-09 | Professor list, search by name, department and course; nearest available slot. |
| FR-10 | Weekly date navigation and generated slots with available, taken and blocked statuses. |
| FR-11 | Booking an available slot, meeting purpose and optional notes. |
| FR-12 | Students select General or Project; project bookings require an eligible team and the matching professor. |
| FR-13 | Guests can book General meetings only. |
| FR-14 | Immediate mock confirmation; availability is rechecked and overlapping confirmed bookings are rejected within the same running app. |
| FR-15 | Role/user-scoped Upcoming, Past and Cancelled lists. |
| FR-16 | Student/guest cancellation of their own future confirmed booking; the slot becomes available again. |
| FR-17 | Professor cancellation of their own future confirmed appointment requires a non-empty reason. |
| FR-18 | Professor Today's appointments filter. |
| FR-19 | Professor can mark their own started confirmed appointment as attended or no-show. |
| FR-20 | Student no-show counts are calculated from the mock appointment records and displayed to professors. |

Other UI work: appointment cards and date grouping, booking and cancellation confirmation, consistent floating success/error snackbars that dismiss automatically, outlined cancellation button, and safe-area handling for long lists. The professor appointment view does not offer the student booking action.

## 2. Run the standalone demo

From the repository root, using the project's Flutter SDK:

```bash
flutter pub get
flutter run -t lib/main_dev.dart
```

To select a specific connected Android device:

```bash
flutter devices
flutter run -d <device-id> -t lib/main_dev.dart
```

The demo entry point is separate from `lib/main.dart`. No login or backend connection is required for the appointment demo.

For role testing, edit the role and user ID passed to AppointmentScreen in `lib/main_dev.dart`:

| Role | Example user ID |
| --- | --- |
| `enUserType.student` | `mock-student-01` |
| `enUserType.professor` | `P001` |
| `enUserType.guest` | A separate non-empty mock guest ID (use a fresh ID to test guest bookings). |

Mock appointment dates are generated relative to the current date. A professor fixture can be used to test attendance for today's meetings. Hot restart or stopping the app resets in-memory changes.

## 3. Code map

- `lib/Appointment/Bloc/`: appointment list, professor search, booking slots, cancellation and attendance BLoCs, events and states.
- `lib/Appointment/Data/`: mock appointments, professors, office hours and project teams; slot generator and appointment/professor/slot services.
- `lib/Appointment/View/Screens/`: appointment list, new appointment/professor search and office-hour booking.
- `lib/Appointment/View/Widgets/`: appointment/professor/slot cards and booking dialogs. The active booking-purpose flow supports General and Project.
- `lib/models/dto_appointment.dart`: appointment status, timing, user, note, meeting/team metadata, cancellation and attendance-related data.
- `lib/models/dto_appointment_slot.dart`: time slot and slot status.
- `lib/models/dto_prof.dart`: search and next-slot fields; retains the original educationLevel field and serializes it alongside the original API fields. New search fields are opt-in for serialization.
- `lib/Helpers/app_snack_bar.dart`: reusable feedback styling.
- `lib/main_dev.dart`: standalone development entry point.

## 4. Changes outside Appointment

- `lib/Home/View/Screens/home_screen.dart`: displays the signed-in user's next confirmed appointment using AppointmentBloc, reloads when the Home page becomes active, and connects View all to appointments.
- `lib/Helpers/Navigation/pages_navigator.dart`: accepts and passes userType and userId to Home and Appointment; disposes its PageController.
- `lib/Helpers/Navigation/custom_nav_bar.dart`: immutable widget fields, const constructor and navigation items; analyzer cleanup.
- `lib/Auth/presentation/screens/login_screen.dart`: passes the existing authenticated state's userType and userId to PagesNavigator. No new authentication or backend logic is introduced.
- `lib/Profile/Bloc/Prof/profile_bloc.dart`: fixes the case-sensitive profile_service.dart import for Linux.
- `test/widget_test.dart`: replaces the obsolete counter test with a navigation/user identity test.

Professor registration changes, analyzer platform exclusions and the Flutter-generated Android Gradle migration flags are not required for the appointment feature handoff. Review those separately with the relevant owners. The Gradle flags may be needed locally depending on the Flutter/Android build environment.

## 5. Verification

```bash
flutter analyze lib/Appointment lib/models/dto_prof.dart
flutter test
```

Latest reported results:
- Analyzer: No issues found.
- Tests: 59 passed (full test suite at the time of handoff).

Test coverage includes office-hour slot generation, slot availability, booking validation, project booking restrictions, appointment list/BLoC behavior, cancellation and booking-dialog behavior. Booking BLoC regression tests verify successful General and Project bookings stop loading. Student and professor appointment views, booking/cancellation flows, attendance and no-show display were exercised on a physical Android phone. A final physical-device check of the project-meeting flow is recommended; automated project-booking tests passed. End-to-end login, backend, iOS, notifications and concurrent requests from separate devices were not verified by this appointment demo.

## 6. Integration checklist and limitations

- Replace mock repositories/services with backend-backed data and stable authenticated IDs. The demo professor IDs and student/team IDs are placeholders, not backend identifiers.
- Use actual office hours, blocked dates, office locations, slot durations, professor/course information and team membership from the corresponding modules. FR-06–08 are outside this handoff except for consuming demo office-hour data.
- Persist booking, cancellation reason, attendance and no-show information. In-memory mutations do not survive restarts.
- Enforce ownership and role permissions on the server. Client-side checks alone are not a security boundary.
- Enforce non-overlapping bookings atomically on the server (especially FR-14 and NFR-06). Local validation does not prevent simultaneous bookings by different devices.
- The slot display uses mock availability; when integrating changed office-hour durations, ensure display and booking validation both detect overlapping intervals.
- Resolve attendee display names from real user records rather than displaying mock user IDs.
- Connect Project meetings to actual course teams and enforce membership on the backend.
- Connect booking/cancellation notifications and the 24-hour reminder (FR-43). Local snackbars are only immediate UI feedback, not push notifications. Notification implementation is handled separately.
- Coordinate the professor Schedule/office-hour management screen and any remaining design refinements with the responsible modules. Today's appointment list is available in the appointment screen.
- Full app authentication and server integration must be validated after merging. The mock-only entry point intentionally bypasses login.
