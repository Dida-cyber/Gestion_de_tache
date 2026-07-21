import 'priority.dart';

// Interface pour forcer l'implémentation de la sérialisation JSON
abstract interface class JsonSerializable {
  Map<String, dynamic> toJson();
}

// Classe de base pour toutes nos tâches
abstract class Task implements JsonSerializable {
  final String id;
  String title;
  Priority priority;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.isCompleted = false,
  });

  void markAsCompleted() {
    isCompleted = true;
  }
}

class SimpleTask extends Task {
  SimpleTask({
    required super.id,
    required super.title,
    required super.priority,
    super.isCompleted,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'simple',
      'id': id,
      'title': title,
      'priority': priority.name,
      'isCompleted': isCompleted,
    };
  }
}

class UrgentTask extends Task {
  DateTime deadline;

  UrgentTask({
    required super.id,
    required super.title,
    required super.priority,
    required this.deadline,
    super.isCompleted,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'urgent',
      'id': id,
      'title': title,
      'priority': priority.name,
      'isCompleted': isCompleted,
      'deadline': deadline.toIso8601String(),
    };
  }
}
