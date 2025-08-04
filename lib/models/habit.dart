class Habit {
  final int id;
  String name;
  String frequency; // Daily or Weekly
  int streak;
  DateTime? lastCompleted;

  Habit({
    required this.id,
    required this.name,
    required this.frequency,
    this.streak = 0,
    this.lastCompleted,
  });

  void incrementStreak() {
    streak += 1;
    lastCompleted = DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'frequency': frequency,
      'streak': streak,
      'lastCompleted': lastCompleted?.toIso8601String(),
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      name: json['name'],
      frequency: json['frequency'],
      streak: json['streak'],
      lastCompleted: json['lastCompleted'] != null
          ? DateTime.parse(json['lastCompleted'])
          : null,
    );
  }
}
