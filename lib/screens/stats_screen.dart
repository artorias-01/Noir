import 'package:flutter/material.dart';
import '../models/habit.dart';

class StatsScreen extends StatelessWidget {
  final List<Habit> habits;

  // We require the list of habits to be passed into this screen
  const StatsScreen({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    // 1. Calculate Total Habits
    int totalHabits = habits.length;

    // 2. Calculate Total Completions
    int totalCompletions = habits.fold(
      0, 
      (sum, habit) => sum + habit.completedDates.length
    );

    // 3. Calculate Best Overall Streak
    int bestStreak = 0;
    for (var habit in habits) {
      if (habit.streak > bestStreak) {
        bestStreak = habit.streak;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          '📊 My Progress',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildStatCard(
              title: 'Total Habits Tracked', 
              value: totalHabits.toString(), 
              icon: Icons.checklist, 
              color: Colors.blue,
            ),
            _buildStatCard(
              title: 'Total Completions', 
              value: totalCompletions.toString(), 
              icon: Icons.check_circle_outline, 
              color: Colors.green,
            ),
            _buildStatCard(
              title: 'Best Streak', 
              value: '$bestStreak Days', 
              icon: Icons.local_fire_department, 
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  // A reusable widget to make the stats look like nice, clean cards
  Widget _buildStatCard({
    required String title, 
    required String value, 
    required IconData icon, 
    required Color color
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ),
            Text(
              value,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}