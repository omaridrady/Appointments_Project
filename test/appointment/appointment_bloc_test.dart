import 'package:flutter_test/flutter_test.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_mock_data.dart';

// Expected loading state
final loadingState = isA<AppointmentState>()
    .having((s) => s.isLoading, 'isLoading', true)
    .having((s) => s.isSuccess, 'isSuccess', false)
    .having((s) => s.errorMessage, 'errorMessage', isNull);

// Expected success state
Matcher successState(int count) => isA<AppointmentState>()
    .having((s) => s.isLoading, 'isLoading', false)
    .having((s) => s.isSuccess, 'isSuccess', true)
    .having((s) => s.errorMessage, 'errorMessage', isNull)
    .having((s) => s.appointments.length, 'count', count);

// Expected failure state
final failureState = isA<AppointmentState>()
    .having((s) => s.isLoading, 'isLoading', false)
    .having((s) => s.isSuccess, 'isSuccess', false)
    .having(
      (s) => s.errorMessage,
      'errorMessage',
      'Failed to load appointments',
    );

Future<void> loadAndExpect(AppointmentBloc bloc, Matcher expectedState) async {
  final expectation = expectLater(
    bloc.stream,
    emitsInOrder([loadingState, expectedState]),
  );

  bloc.add(LoadAppointments());

  await expectation;
}

void main() {
  group('AppointmentBloc Tests', () {
    // Test 1
    test('Initial state is correct', () {
      final bloc = AppointmentBloc();
      addTearDown(bloc.close);

      expect(bloc.state.appointments, isEmpty);
      expect(bloc.state.isLoading, false);
      expect(bloc.state.isSuccess, false);
      expect(bloc.state.errorMessage, isNull);
    });

    // Test 2
    test('Loads 15 appointments successfully', () async {
      final bloc = AppointmentBloc();
      addTearDown(bloc.close);

      await loadAndExpect(bloc, successState(15));
    });

    // Test 3
    test('Handles empty appointments', () async {
      final bloc = AppointmentBloc(fetchAppointments: () async => []);
      addTearDown(bloc.close);

      await loadAndExpect(bloc, successState(0));
    });

    // Test 4
    test('Handles loading failure', () async {
      final bloc = AppointmentBloc(
        fetchAppointments: () async {
          throw Exception('Connection failed');
        },
      );
      addTearDown(bloc.close);

      await loadAndExpect(bloc, failureState);
    });

    // Test 5
    test('Retries successfully after failure', () async {
      int attempts = 0;

      final bloc = AppointmentBloc(
        fetchAppointments: () async {
          attempts++;

          if (attempts == 1) {
            throw Exception('Connection failed');
          }

          return AppointmentMockData.getAppointments();
        },
      );
      addTearDown(bloc.close);

      await loadAndExpect(bloc, failureState);
      await loadAndExpect(bloc, successState(15));

      expect(attempts, 2);
      expect(bloc.state.errorMessage, isNull);
    });

    // Test 6
    test('Reloads without duplicate appointments', () async {
      final bloc = AppointmentBloc(
        fetchAppointments: () async => AppointmentMockData.getAppointments(),
      );
      addTearDown(bloc.close);

      await loadAndExpect(bloc, successState(15));
      await loadAndExpect(bloc, successState(15));

      final ids = bloc.state.appointments
          .map((appointment) => appointment.id)
          .toSet();

      expect(ids.length, 15);
    });
  });
}
