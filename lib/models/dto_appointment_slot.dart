enum SlotStatus { available, taken, blocked }

class DtoAppointmentSlot {
  final DateTime startTime;
  final DateTime endTime;
  final SlotStatus status;

  const DtoAppointmentSlot({
    required this.startTime,
    required this.endTime,
    required this.status,
  });
}
