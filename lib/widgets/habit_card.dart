import 'package:flutter/material.dart';
import 'dart:ui';
import '../models/habit.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onCalendarTap;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onTap,
    required this.onToggle,
    required this.onCalendarTap,
  });

  String _categoryEmoji(String category) {
    switch (category) {
      case 'Health': return '💪';
      case 'Mind': return '🧠';
      case 'Finance': return '💰';
      case 'Social': return '👥';
      case 'Creativity': return '🎨';
      default: return '⭐';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.colorValue);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: isDark 
                  ? Colors.white.withOpacity(0.05) 
                  : Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark 
                    ? Colors.white.withOpacity(0.1) 
                    : Colors.white.withOpacity(0.6),
                width: 1.5,
              ),
            ),
            child: ListTile(
              onTap: onTap,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: color.withOpacity(isDark ? 0.3 : 0.15),
                child: Text(
                  _categoryEmoji(habit.category),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              title: Text(
                habit.name,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              subtitle: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_fire_department, size: 14, color: habit.streak > 0 ? Colors.orange : Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${habit.streak} day streak',
                        style: TextStyle(color: habit.streak > 0 ? Colors.orange : Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      habit.category,
                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.calendar_month, color: isDark ? Colors.white54 : Colors.grey.shade600),
                    onPressed: onCalendarTap,
                  ),
                  GestureDetector(
                    onTap: onToggle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: habit.isCompletedToday ? color : Colors.transparent,
                        border: Border.all(
                          color: habit.isCompletedToday ? color : (isDark ? Colors.white30 : Colors.grey.shade400),
                          width: 2,
                        ),
                      ),
                      child: habit.isCompletedToday
                          ? const Icon(Icons.check, color: Colors.white, size: 20)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.drag_handle, color: isDark ? Colors.white30 : Colors.grey.shade400),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}