import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/habit.dart';

class CalendarScreen extends StatelessWidget {
  final Habit habit;

  const CalendarScreen({super.key, required this.habit});

  // Helper method to check if a day should be colored in
  Widget? _buildCalendarDay(BuildContext context, DateTime day, DateTime focusedDay) {
    String dateStr = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    bool isCompleted = habit.completedDates.contains(dateStr);

    if (isCompleted) {
      return Container(
        margin: const EdgeInsets.all(6.0),
        decoration: BoxDecoration(
          color: Color(habit.colorValue),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(habit.colorValue).withOpacity(0.4),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
    return null; 
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.colorValue);
    // Check if we are in Dark Mode
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          '${habit.name} History',
          style: const TextStyle(fontWeight: FontWeight.bold), 
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            // Switch calendar background based on theme
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: DateTime.now(),
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false, 
              titleCentered: true,
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: _buildCalendarDay,
              todayBuilder: _buildCalendarDay,
              outsideBuilder: _buildCalendarDay,
            ),
          ),
        ),
      ),
    );
  }
}