import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_graph.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController nameController = TextEditingController();
  String selectedFrequency = 'Daily';

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        String tempFrequency = selectedFrequency;
        nameController.clear();
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Habit'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Habit name',
                      border: OutlineInputBorder(),
                      prefixIcon:
                          Icon(Icons.emoji_events, color: Colors.pink[400]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Frequency:'),
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: tempFrequency,
                        items: const ['Daily', 'Weekly']
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => tempFrequency = val);
                          }
                        },
                        dropdownColor: Colors.pink[50],
                        style: const TextStyle(
                            color: Colors.purple, fontWeight: FontWeight.bold),
                        icon: const Icon(Icons.arrow_drop_down,
                            color: Colors.purple),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink[400],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  onPressed: () {
                    setState(() => selectedFrequency = tempFrequency);
                    Provider.of<HabitProvider>(context, listen: false)
                        .addHabit(nameController.text, tempFrequency);
                    Navigator.pop(context);
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, habit) {
    final controller = TextEditingController(text: habit.name);
    String freq = habit.frequency;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: const Text('Edit Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Frequency:'),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: freq,
                    items: ['Daily', 'Weekly']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => freq = val!),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Provider.of<HabitProvider>(context, listen: false)
                    .editHabit(habit.id, controller.text, freq);
                Navigator.pop(context);
              },
              child: const Text('Save'),
            )
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context);
    final habits = provider.habits;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Habit Tracker"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                ...habits.map(
                  (habit) => Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            habit.streak > 0 ? Colors.green : Colors.grey,
                        child: Text(habit.streak.toString(),
                            style: const TextStyle(color: Colors.white)),
                      ),
                      title: Text(habit.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle:
                          Text('Streak: ${habit.streak} - ${habit.frequency}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              habit.lastCompleted != null &&
                                      habit.lastCompleted!.day ==
                                          DateTime.now().day &&
                                      habit.lastCompleted!.month ==
                                          DateTime.now().month &&
                                      habit.lastCompleted!.year ==
                                          DateTime.now().year
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: habit.lastCompleted != null &&
                                      habit.lastCompleted!.day ==
                                          DateTime.now().day &&
                                      habit.lastCompleted!.month ==
                                          DateTime.now().month &&
                                      habit.lastCompleted!.year ==
                                          DateTime.now().year
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                            tooltip: habit.lastCompleted != null &&
                                    habit.lastCompleted!.day ==
                                        DateTime.now().day &&
                                    habit.lastCompleted!.month ==
                                        DateTime.now().month &&
                                    habit.lastCompleted!.year ==
                                        DateTime.now().year
                                ? 'Completed Today'
                                : 'Mark Complete',
                            onPressed: habit.lastCompleted != null &&
                                    habit.lastCompleted!.day ==
                                        DateTime.now().day &&
                                    habit.lastCompleted!.month ==
                                        DateTime.now().month &&
                                    habit.lastCompleted!.year ==
                                        DateTime.now().year
                                ? null
                                : () => provider.markComplete(habit.id),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            tooltip: 'Edit',
                            onPressed: () => _showEditDialog(context, habit),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Delete',
                            onPressed: () => provider.deleteHabit(habit.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text("Habit Graph",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                HabitGraph(habits: habits),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pink[400],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            elevation: 8,
          ),
          icon: const Icon(Icons.add, size: 28),
          label: const Text('Add Habit', style: TextStyle(fontSize: 18)),
          onPressed: () => _showAddDialog(context),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
