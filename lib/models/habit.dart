class Habit {
  String id;
  String name;
  String category;
  int colorValue; // stores color as an integer
  List<String> completedDates; // e.g. ["2026-03-24", "2026-03-23"]
  bool reminderEnabled;
  int reminderHour;
  int reminderMinute;

  Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.colorValue,
    List<String>? completedDates,
    this.reminderEnabled = false,
    this.reminderHour = 8,
    this.reminderMinute = 0,
  }) : completedDates = completedDates ?? [];

  // How many days in a row the habit was completed (streak)
 int get streak {
    int count = 0;
    DateTime day = DateTime.now();
    String todayStr = _formatDate(day);

    // --- THE FIX ---
    // If today is NOT completed yet, we shouldn't lose our active streak!
    // We step back exactly one day to start counting from yesterday instead.
    if (!completedDates.contains(todayStr)) {
      day = day.subtract(const Duration(days: 1));
    }
    // ---------------

    while (true) {
      String dateStr = _formatDate(day);
      if (completedDates.contains(dateStr)) {
        count++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return count;
  }

  // Was this habit completed today?
  bool get isCompletedToday {
    return completedDates.contains(_formatDate(DateTime.now()));
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // Save to/from SharedPreferences (converts to a simple Map)
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'colorValue': colorValue,
        'completedDates': completedDates,
        'reminderEnabled': reminderEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  factory Habit.fromMap(Map<String, dynamic> map) => Habit(
        id: map['id'],
        name: map['name'],
        category: map['category'],
        colorValue: map['colorValue'],
        completedDates: List<String>.from(map['completedDates']),
        reminderEnabled: map['reminderEnabled'] ?? false,
        reminderHour: map['reminderHour'] ?? 8,
        reminderMinute: map['reminderMinute'] ?? 0,
      );
}