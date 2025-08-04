import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/storage_service.dart';

class HabitProvider with ChangeNotifier {
  List<Habit> _habits = [];
  final StorageService _storageService = StorageService();

  List<Habit> get habits => _habits;

  void loadHabits() async {
    _habits = await _storageService.loadHabits();
    notifyListeners();
  }

  void saveHabits() {
    _storageService.saveHabits(_habits);
  }

  void addHabit(String name, String frequency) {
    final habit = Habit(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name,
      frequency: frequency,
    );
    _habits.add(habit);
    saveHabits();
    notifyListeners();
  }

  void deleteHabit(int id) {
    _habits.removeWhere((habit) => habit.id == id);
    saveHabits();
    notifyListeners();
  }

  void editHabit(int id, String newName, String newFrequency) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index != -1) {
      _habits[index].name = newName;
      _habits[index].frequency = newFrequency;
      saveHabits();
      notifyListeners();
    }
  }

  void markComplete(int id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final now = DateTime.now();
      final habit = _habits[index];
      final lastCompleted = habit.lastCompleted;

      bool canIncrement = false;
      if (habit.frequency == 'Daily') {
        if (lastCompleted == null ||
            now.difference(lastCompleted).inDays >= 1) {
          canIncrement = true;
        }
      } else if (habit.frequency == 'Weekly') {
        // Only allow increment if 7 days have passed since last completion
        if (lastCompleted == null ||
            now.difference(lastCompleted).inDays >= 7) {
          canIncrement = true;
        }
      }

      if (canIncrement) {
        habit.incrementStreak();
        saveHabits(); // persist
        notifyListeners();
      }
    }
  }
}
