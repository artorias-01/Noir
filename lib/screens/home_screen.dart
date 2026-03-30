import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:confetti/confetti.dart';
import '../models/habit.dart';
import '../widgets/habit_card.dart';
import 'add_habit_screen.dart';
import 'stats_screen.dart';
import 'calendar_screen.dart';
import '../services/notification_service.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Habit> habits = [];
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _loadHabits();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> habitStrings = prefs.getStringList('habits') ?? [];
    setState(() {
      habits = habitStrings.map((s) => Habit.fromMap(jsonDecode(s))).toList();
    });
  }

  Future<void> _saveHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> habitStrings = habits.map((h) => jsonEncode(h.toMap())).toList();
    await prefs.setStringList('habits', habitStrings);
  }

void _toggleHabit(Habit habit) {
    setState(() {
      final today = _formatDate(DateTime.now());
      if (habit.isCompletedToday) {
        habit.completedDates.remove(today);
      } else {
        habit.completedDates.add(today);
        _confettiController.play();

        ScaffoldMessenger.of(context).clearSnackBars(); 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _getMotivationalMessage(habit.name, habit.category),
              // --- FIXED: Explicitly set the text color to white! ---
              style: const TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.bold, 
                fontSize: 15,
              ),
              // ------------------------------------------------------
            ),
            behavior: SnackBarBehavior.floating, 
            backgroundColor: Theme.of(context).brightness == Brightness.dark 
                ? const Color(0xFF303030) 
                : Colors.black87,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 3), 
          ),
        );
      }
    });
    _saveHabits();
  }
  String _formatDate(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  // --- NEW: Dynamic Message Generator ---
  // --- UPGRADED: Massive Dynamic Message Generator ---
  String _getMotivationalMessage(String habitName, String category) {
    final random = Random();
    List<String> messages = [];

    switch (category) {
      case 'Health':
        messages = [
          'Your body thanks you! 💪',
          'Crushing those physical goals!',
          'Health is wealth. Great job!',
          'One step closer to your best self. 🏃‍♂️',
          'Fueling the machine today!',
          'Sweat now, shine later. ✨',
          'That is how champions are made.',
          'Vitality +1! 🔋',
          'Endorphins incoming!',
          'Taking care of your temple. 🙏'
        ];
        break;
      case 'Mind':
        messages = [
          'Brain power +100! 🧠',
          'Mental clarity achieved today.',
          'Stay sharp, great work!',
          'Peace of mind activated. 🧘',
          'Expanding your horizons today.',
          'Nourishing the soul.',
          'A quiet mind is a powerful mind. 🌌',
          'Focus level: Expert.',
          'Leveling up your intellect! 📚',
          'Zen mode unlocked. 🍵'
        ];
        break;
      case 'Finance':
        messages = [
          'Future you is going to be rich! 💰',
          'Smart money moves today.',
          'Ka-ching! Habit complete. 💵',
          'Building that empire, one day at a time.',
          'Financial freedom loading...',
          'Warren Buffett would be proud. 📈',
          'Securing the bag! 🎒',
          'Pennies make dollars. Great job!',
          'Investing in yourself today. 🏦',
          'Wealth is a habit, not an event.'
        ];
        break;
      case 'Creativity':
        messages = [
          'Let the juices flow! 🎨',
          'Creating your own reality today.',
          'Another day, another masterpiece.',
          'The world needs your art. 🌍',
          'Imagination unlocked! 🗝️',
          'Making something out of nothing. ✨',
          'Channeling pure inspiration.',
          'Your creativity is a muscle. Good flex!',
          'Painting your own path today. 🖌️',
          'Brilliant ideas are brewing. ☕'
        ];
        break;
      default:
        messages = [
          'Way to go with $habitName! 🎉',
          'Consistency is key. Keep it up!',
          '$habitName complete. You are on fire! 🔥',
          'Another day, another victory.',
          'You showed up today. That is what counts.',
          'Small steps lead to giant leaps. 🚀',
          'Discipline equals freedom.',
          'Proud of you for knocking this out!',
          'Momentum is building! 🚂',
          'Checking boxes and taking names. ✅'
        ];
    }
    
    return messages[random.nextInt(messages.length)];
  }
  // ---------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true, 
      backgroundColor: Colors.transparent, 
      
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0,
        title: Text(
          'My Habits',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_active, color: isDark ? Colors.blue.shade300 : Colors.blue),
            onPressed: () async {
              await NotificationService.showTestNotification();
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StatsScreen(habits: habits),
                  ),
                );
              },
              icon: Icon(Icons.bar_chart_rounded, color: isDark ? Colors.white70 : Colors.black54),
              label: Text(
                'Stats',
                style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark 
                ? [const Color(0xFF000000), const Color(0xFF1C1C1E), const Color(0xFF2C2C2E)] 
                : [const Color(0xFFE0C3FC), const Color(0xFF8EC5FC)],
          ),
        ),
        child: SafeArea( 
          child: Stack(
            children: [
              habits.isEmpty ? _buildEmptyState() : _buildHabitList(),
              
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final newHabit = await Navigator.push<Habit>(
            context,
            MaterialPageRoute(
              builder: (context) => const AddHabitScreen(),
            ),
          );

          if (newHabit != null) {
            setState(() {
              habits.add(newHabit);
            });
            
            _saveHabits(); 

            if (newHabit.reminderEnabled) {
              NotificationService.scheduleDailyReminder(
                id: newHabit.id.hashCode, 
                title: 'Habit Reminder',
                body: 'Time to complete: ${newHabit.name}!',
                hour: newHabit.reminderHour,
                minute: newHabit.reminderMinute,
              );
            }
          }
        },
        icon: const Icon(Icons.add),
        label: const Text(
          'New Habit', 
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🌟', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'No habits yet!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap + New Habit to get started',
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: habits.length,
      onReorder: (int oldIndex, int newIndex) {
        setState(() {
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }
          final Habit item = habits.removeAt(oldIndex);
          habits.insert(newIndex, item);
        });
        _saveHabits();
      },
      itemBuilder: (context, index) {
        final habit = habits[index];
        
        return Dismissible(
          key: Key(habit.id), 
          direction: DismissDirection.endToStart, 
          background: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
          ),
          onDismissed: (direction) {
            if (habit.reminderEnabled) {
              NotificationService.cancelReminder(habit.id.hashCode);
            }
            setState(() {
              habits.removeAt(index);
            });
            _saveHabits();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${habit.name} deleted')),
            );
          },
          child: HabitCard(
            habit: habit,
            onToggle: () => _toggleHabit(habit),
            onCalendarTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CalendarScreen(habit: habit)),
              );
            },
            onTap: () async {
              final updatedHabit = await Navigator.push<Habit>(
                context,
                MaterialPageRoute(builder: (context) => AddHabitScreen(habitToEdit: habit)),
              );

              if (updatedHabit != null) {
                setState(() {
                  habits[index] = updatedHabit;
                });
                _saveHabits();
                NotificationService.cancelReminder(habit.id.hashCode);
                if (updatedHabit.reminderEnabled) {
                  NotificationService.scheduleDailyReminder(
                    id: updatedHabit.id.hashCode,
                    title: 'Habit Reminder',
                    body: 'Time to complete: ${updatedHabit.name}!',
                    hour: updatedHabit.reminderHour,
                    minute: updatedHabit.reminderMinute,
                  );
                }
              }
            },
          ),
        );
      },
    );
  }
}