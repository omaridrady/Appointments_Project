import 'package:appointments_projects_app/models/dto_appointment_slot.dart';

class AppointmentSlotState {
  final List<DtoAppointmentSlot> slots;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  final bool isBooking;
  final bool bookingSuccess;
  final String? bookingErrorMessage;

  const AppointmentSlotState({
    this.slots = const [],
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.isBooking = false,
    this.bookingSuccess = false,
    this.bookingErrorMessage,
  });

  AppointmentSlotState copyWith({
    List<DtoAppointmentSlot>? slots,
    bool? isLoading,
    bool? isSuccess,
    String? Function()? errorMessage,
    bool? isBooking,
    bool? bookingSuccess,
    String? Function()? bookingErrorMessage,
  }) {
    return AppointmentSlotState(
      slots: slots ?? this.slots,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isBooking: isBooking ?? this.isBooking,
      bookingSuccess: bookingSuccess ?? this.bookingSuccess,
      bookingErrorMessage: bookingErrorMessage != null
          ? bookingErrorMessage()
          : this.bookingErrorMessage,
    );
  }
}
