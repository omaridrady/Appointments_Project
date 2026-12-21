/// Same values as the API's enSlotStatus (sent in camelCase).
enum enSlotStatus { available, booked }

/// A bookable slot (the API's dtoSlots).
///
/// The API sends only the time of day ("13:42:00") for one requested date;
/// the app keeps the full date and time because its booking screen shows
/// slots from several days.
class DtoSlots {
  final DateTime startTime;
  final DateTime endTime;
  final enSlotStatus status;

  const DtoSlots({
    required this.startTime,
    required this.endTime,
    this.status = enSlotStatus.available,
  });

  factory DtoSlots.fromJson(Map<String, dynamic> json, DateTime date) {
    DateTime onDate(String time) {
      final parts = time.split(':');
      return DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    }

    return DtoSlots(
      startTime: onDate(json["startTime"]),
      endTime: onDate(json["endTime"]),
      status: enSlotStatus.values.byName(json["status"]),
    );
  }
}
