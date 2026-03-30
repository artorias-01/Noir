import 'package:flutter/material.dart';
import '../models/habit.dart';

class AddHabitScreen extends StatefulWidget {
  // --- NEW: Optional habit parameter ---
  final Habit? habitToEdit;

  const AddHabitScreen({super.key, this.habitToEdit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  
  int _selectedColor = Colors.blue.value; 
  bool _reminderEnabled = false;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);

  final List<Color> _colorOptions = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
  ];

  // --- NEW: Pre-fill data if we are editing ---
  @override
  void initState() {
    super.initState();
    if (widget.habitToEdit != null) {
      _nameController.text = widget.habitToEdit!.name;
      _categoryController.text = widget.habitToEdit!.category;
      _selectedColor = widget.habitToEdit!.colorValue;
      _reminderEnabled = widget.habitToEdit!.reminderEnabled;
      _selectedTime = TimeOfDay(
        hour: widget.habitToEdit!.reminderHour, 
        minute: widget.habitToEdit!.reminderMinute,
      );
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
      });
    }
  }

  void _saveHabit() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    // --- NEW: Keep old ID and dates if editing, otherwise create new ---
    final isEditing = widget.habitToEdit != null;
    
    final savedHabit = Habit(
      id: isEditing ? widget.habitToEdit!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      category: _categoryController.text.trim().isEmpty 
          ? 'General' 
          : _categoryController.text.trim(),
      colorValue: _selectedColor,
      completedDates: isEditing ? widget.habitToEdit!.completedDates : [],
      reminderEnabled: _reminderEnabled,
      reminderHour: _selectedTime.hour,
      reminderMinute: _selectedTime.minute,
    );

    Navigator.pop(context, savedHabit);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.habitToEdit != null;
    // --- NEW: Check if we are in Dark Mode ---
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Habit' : 'Add New Habit'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Habit Name (e.g., Drink Water)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Category (e.g., Health)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            
            Container(
              decoration: BoxDecoration(
                // --- FIXED: Adapt to Dark Mode ---
                color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100,
                // ---------------------------------
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Enable Daily Reminder'),
                    value: _reminderEnabled,
                    activeColor: Colors.blue,
                    onChanged: (bool value) {
                      setState(() {
                        _reminderEnabled = value;
                      });
                    },
                  ),
                  if (_reminderEnabled) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.access_time),
                      title: const Text('Reminder Time'),
                      trailing: Text(
                        _selectedTime.format(context),
                        style: const TextStyle(
                          fontSize: 16, 
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      onTap: _pickTime,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text('Select Color:', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _colorOptions.map((color) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = color.value;
                    });
                  },
                  child: CircleAvatar(
                    backgroundColor: color,
                    radius: 20,
                    child: _selectedColor == color.value
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveHabit,
                child: Text(isEditing ? 'Update Habit' : 'Save Habit', style: const TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}