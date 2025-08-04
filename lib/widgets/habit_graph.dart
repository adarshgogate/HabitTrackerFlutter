import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitGraph extends StatelessWidget {
  final List<Habit> habits;

  const HabitGraph({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) {
      return const Center(child: Text("No data for graph."));
    }

    // Show a bar for each day in the last 7 days, for each habit
    final now = DateTime.now();
    final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));

    // For each habit, count completions per day (if lastCompleted matches that day)
    List<BarChartGroupData> barGroups = [];
    for (int i = 0; i < habits.length; i++) {
      final habit = habits[i];
      List<double> dailyCompletions = List.filled(7, 0);
      if (habit.lastCompleted != null) {
        for (int d = 0; d < 7; d++) {
          if (habit.lastCompleted!.year == days[d].year &&
              habit.lastCompleted!.month == days[d].month &&
              habit.lastCompleted!.day == days[d].day) {
            dailyCompletions[d] = 1;
          }
        }
      }
      // Sum for this habit
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: dailyCompletions.reduce((a, b) => a + b),
              color: Colors.deepPurple,
              width: 18,
              borderRadius: BorderRadius.circular(4),
            )
          ],
        ),
      );
    }

    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barGroups: barGroups,
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final index = value.toInt();
                  if (index >= 0 && index < habits.length) {
                    return Text(
                      habits[index].name.length > 6
                          ? habits[index].name.substring(0, 6)
                          : habits[index].name,
                      style: const TextStyle(fontSize: 10),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
