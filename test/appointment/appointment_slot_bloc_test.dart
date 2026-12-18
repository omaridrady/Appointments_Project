import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_slot_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_slot_event.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/user_type.dart';

void main() {
  final slot = DtoAppointmentSlot(
    startTime: DateTime(2026, 12, 22, 11, 0),
    endTime: DateTime(2026, 12, 22, 11, 10),
    status: SlotStatus.available,
  );

  AppointmentSlotBloc createBloc(
    Future<List<DtoAppointmentSlot>> Function() fetch,
  ) {
    final bloc = AppointmentSlotBloc(
      professorId: "P001",
      slotDuration: 10,
      fetchSlots: fetch,
    );

    addTearDown(bloc.close);

    return bloc;
  }

  group('AppointmentSlotBloc', () {
    test('Initial state is correct', () {
      final bloc = createBloc(() async => []);

      expect(bloc.state.slots, isEmpty);
      expect(bloc.state.isLoading, isFalse);
      expect(bloc.state.isSuccess, isFalse);
      expect(bloc.state.errorMessage, isNull);
    });

    test('Emits loading then success with slots', () async {
      final completer = Completer<List<DtoAppointmentSlot>>();
      final bloc = createBloc(() => completer.future);

      final loading = bloc.stream.firstWhere((state) => state.isLoading);

      bloc.add(LoadAppointmentSlots());

      await loading;
      expect(bloc.state.isLoading, isTrue);

      final success = bloc.stream.firstWhere((state) => state.isSuccess);

      completer.complete([slot]);

      final state = await success;

      expect(state.isLoading, isFalse);
      expect(state.slots, [slot]);
      expect(state.errorMessage, isNull);
    });

    test('Empty slots are a successful result', () async {
      final bloc = createBloc(() async => []);

      final success = bloc.stream.firstWhere((state) => state.isSuccess);

      bloc.add(LoadAppointmentSlots());

      final state = await success;

      expect(state.slots, isEmpty);
      expect(state.isLoading, isFalse);
      expect(state.errorMessage, isNull);
    });

    test('Handles service failure', () async {
      final bloc = createBloc(() async => throw Exception("Network error"));

      final failure = bloc.stream.firstWhere(
        (state) => state.errorMessage != null,
      );

      bloc.add(LoadAppointmentSlots());

      final state = await failure;

      expect(state.isLoading, isFalse);
      expect(state.isSuccess, isFalse);
      expect(state.errorMessage, "Failed to load office hours");
    });

    test('Retry clears the error and loads successfully', () async {
      int calls = 0;

      final completer = Completer<List<DtoAppointmentSlot>>();

      final bloc = createBloc(() async {
        calls++;

        if (calls == 1) {
          throw Exception("Network error");
        }

        return completer.future;
      });

      final failure = bloc.stream.firstWhere(
        (state) => state.errorMessage != null,
      );

      bloc.add(LoadAppointmentSlots());

      await failure;

      final loading = bloc.stream.firstWhere((state) => state.isLoading);

      bloc.add(LoadAppointmentSlots());

      final loadingState = await loading;
      expect(loadingState.errorMessage, isNull);

      final success = bloc.stream.firstWhere((state) => state.isSuccess);

      completer.complete([slot]);

      final state = await success;

      expect(state.slots, [slot]);
      expect(state.errorMessage, isNull);
      expect(calls, 2);
    });

    test('Ignores duplicate loading requests', () async {
      int calls = 0;

      final completer = Completer<List<DtoAppointmentSlot>>();

      final bloc = createBloc(() {
        calls++;
        return completer.future;
      });

      final loading = bloc.stream.firstWhere((state) => state.isLoading);

      bloc.add(LoadAppointmentSlots());

      await loading;

      bloc.add(LoadAppointmentSlots());

      await Future<void>.delayed(Duration.zero);

      expect(calls, 1);

      final success = bloc.stream.firstWhere((state) => state.isSuccess);

      completer.complete([slot]);

      await success;

      expect(calls, 1);
    });
    for (final meetingType in MeetingType.values) {
      test('Successful ${meetingType.name} booking stops loading', () async {
        final professor = DtoProf(
          id: "P001",
          name: "Dr. Amjad Hudaib",
          slotDuration: 10,
          officeLocation: "CIS Faculty Offices",
        );

        final slots = await AppointmentSlotService.getUpcomingSlots(
          professorId: professor.id,
          slotDuration: professor.slotDuration,
        );

        final availableSlot = slots.firstWhere(
          (item) => item.status == SlotStatus.available,
        );

        final bloc = createBloc(() async => slots);
        int emissionCount = 0;

        final subscription = bloc.stream.listen((_) {
          emissionCount++;
        });

        addTearDown(subscription.cancel);

        final bookingStates = bloc.stream
            .take(2)
            .toList()
            .timeout(const Duration(seconds: 5));

        bloc.add(
          BookAppointment(
            userId: "mock-student-01",
            userType: enUserType.student,
            professor: professor,
            slot: availableSlot,
            meetingType: meetingType,
            teamId: meetingType == MeetingType.project ? "mock-team-01" : null,
          ),
        );

        final states = await bookingStates;

        expect(states.first.isBooking, isTrue);
        expect(states.last.isBooking, isFalse);
        expect(states.last.bookingSuccess, isTrue);
        expect(states.last.bookingErrorMessage, isNull);
        await Future<void>.delayed(Duration.zero);

        expect(emissionCount, 2);
        expect(bloc.state.isBooking, isFalse);
        expect(bloc.state.bookingSuccess, isTrue);
        expect(bloc.state.bookingErrorMessage, isNull);
      });
    }
  });
}
