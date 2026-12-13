/// Prepares the slots the server returned for the booking form.
class FilterAvailableSlots {
  const FilterAvailableSlots();

  /// - For today, slots that already passed are removed.
  /// - [keepTime] (the time of the appointment being edited) is always in
  ///   the list, even when the server no longer offers it.
  List<String> call({
    required List<String> slots,
    required DateTime date,
    required DateTime now,
    String? keepTime,
  }) {
    var result = List<String>.from(slots);

    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    if (isToday) {
      result = result.where((slot) => _isAfter(slot, now)).toList();
    }

    if (keepTime != null && keepTime.isNotEmpty) {
      final keep = _prefix(keepTime);
      if (!result.any((s) => _prefix(s) == keep)) {
        result.insert(0, keepTime);
      }
    }
    return result;
  }

  String _prefix(String time) => time.length >= 5 ? time.substring(0, 5) : time;

  /// Reads "HH:mm", "hh:mm AM/PM" (also Arabic ص/م). An unreadable slot is kept.
  bool _isAfter(String slot, DateTime now) {
    final clean = slot.trim().toLowerCase();
    final isPm = clean.contains('pm') || clean.contains('م');
    final isAm = clean.contains('am') || clean.contains('ص');

    final parts = clean.replaceAll(RegExp(r'[^0-9:]'), '').split(':');
    if (parts.isEmpty || int.tryParse(parts[0]) == null) return true;

    var hour = int.parse(parts[0]);
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    if (isPm && hour < 12) {
      hour += 12;
    } else if (isAm && hour == 12) {
      hour = 0;
    }

    return DateTime(now.year, now.month, now.day, hour, minute).isAfter(now);
  }
}
