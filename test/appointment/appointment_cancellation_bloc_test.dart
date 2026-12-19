import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

void main() {
  final appointment = DtoAppointment(
    id: 101,
    professorId: "P001",
    professorName: "Dr. Amjad Hudaib",
    reason: "Course inquiry",
    startTime: DateTime.now().add(const Duration(days: 1)),
    location: "CIS Faculty Offices",
    status: AppointmentStatus.confirmed,
    userId: "mock-student-01",
  );

  CancelAppointment cancelEvent() {
    return CancelAppointment(
      appointmentId: appointment.id,
      userId: "mock-student-01",
      userType: enUserType.student,
    );
  }

  Future<void> loadAppointments(AppointmentBloc bloc) async {
    final loaded = bloc.stream.firstWhere(
      (state) => state.isSuccess && !state.isLoading,
    );

    bloc.add(LoadAppointments());

    await loaded;
  }

  test('Cancellation emits loading then success', () async {
    final completer = Completer<DtoAppointment>();

    final bloc = AppointmentBloc(
      fetchAppointments: () async => [appointment],
      cancelAppointment: (_) => completer.future,
    );

    addTearDown(bloc.close);

    await loadAppointments(bloc);

    final loading = bloc.stream.firstWhere((state) => state.isCancelling);

    bloc.add(cancelEvent());

    final loadingState = await loading;

    expect(loadingState.cancellingAppointmentId, appointment.id);
    expect(loadingState.cancellationSuccess, isFalse);

    final success = bloc.stream.firstWhere(
      (state) => state.cancellationSuccess,
    );

    completer.complete(appointment.withStatus(AppointmentStatus.cancelled));

    final successState = await success;

    expect(successState.isCancelling, isFalse);
    expect(successState.cancellationErrorMessage, isNull);
    expect(
      successState.appointments.single.status,
      AppointmentStatus.cancelled,
    );
  });

  test('Handles cancellation failure without changing appointments', () async {
    final bloc = AppointmentBloc(
      fetchAppointments: () async => [appointment],
      cancelAppointment: (_) async {
        throw StateError("Appointment not found");
      },
    );

    addTearDown(bloc.close);

    await loadAppointments(bloc);

    final failure = bloc.stream.firstWhere(
      (state) => state.cancellationErrorMessage != null,
    );

    bloc.add(cancelEvent());

    final failureState = await failure;

    expect(failureState.isCancelling, isFalse);
    expect(failureState.cancellationSuccess, isFalse);
    expect(failureState.cancellationErrorMessage, "Appointment not found");
    expect(
      failureState.appointments.single.status,
      AppointmentStatus.confirmed,
    );
  });

  test('Prevents duplicate cancellation requests', () async {
    int calls = 0;

    final completer = Completer<DtoAppointment>();

    final bloc = AppointmentBloc(
      fetchAppointments: () async => [appointment],
      cancelAppointment: (_) {
        calls++;
        return completer.future;
      },
    );

    addTearDown(bloc.close);

    await loadAppointments(bloc);

    final loading = bloc.stream.firstWhere((state) => state.isCancelling);

    bloc.add(cancelEvent());

    await loading;

    bloc.add(cancelEvent());

    await Future<void>.delayed(Duration.zero);

    expect(calls, 1);

    final success = bloc.stream.firstWhere(
      (state) => state.cancellationSuccess,
    );

    completer.complete(appointment.withStatus(AppointmentStatus.cancelled));

    await success;

    expect(calls, 1);
  });

  test('Retries cancellation successfully after failure', () async {
    int attempts = 0;

    final bloc = AppointmentBloc(
      fetchAppointments: () async => [appointment],
      cancelAppointment: (_) async {
        attempts++;

        if (attempts == 1) {
          throw StateError("Cancellation failed");
        }

        return appointment.withStatus(AppointmentStatus.cancelled);
      },
    );

    addTearDown(bloc.close);

    await loadAppointments(bloc);

    final failure = bloc.stream.firstWhere(
      (state) => state.cancellationErrorMessage != null,
    );

    bloc.add(cancelEvent());

    await failure;

    final success = bloc.stream.firstWhere(
      (state) => state.cancellationSuccess,
    );

    bloc.add(cancelEvent());

    final result = await success;

    expect(attempts, 2);
    expect(result.cancellationErrorMessage, isNull);
    expect(result.appointments.single.status, AppointmentStatus.cancelled);
  });
}
