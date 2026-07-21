import 'dart:convert';
import 'dart:io';

import '../models/task.dart';
import '../models/priority.dart';
import '../exceptions/task_exceptions.dart';
import 'repository.dart';

class TaskRepository implements Repository<Task> {
  final String filePath;
  final List<Task> _tasks = [];

  TaskRepository({this.filePath = 'tasks.json'}) {
    load(); // Charge les données au démarrage
  }

  @override
  void add(Task item) {
    _tasks.add(item);
    save();
  }

  @override
  void remove(String id) {
    int index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw TaskNotFoundException("La tâche avec l'ID $id n'existe pas.");
    }
    _tasks.removeAt(index);
    save();
  }

  @override
  Task getById(String id) {
    int index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw TaskNotFoundException("La tâche avec l'ID $id n'existe pas.");
    }
    return _tasks[index];
  }

  @override
  List<Task> getAll() {
    return List.unmodifiable(_tasks);
  }

  @override
  void save() {
    try {
      final file = File(filePath);
      final List<Map<String, dynamic>> jsonList = _tasks.map((task) => task.toJson()).toList();
      file.writeAsStringSync(jsonEncode(jsonList));
    } catch (e) {
      print("Erreur lors de la sauvegarde : $e");
    }
  }

  @override
  void load() {
    final file = File(filePath);
    if (!file.existsSync()) return;

    try {
      final jsonString = file.readAsStringSync();
      final List<dynamic> jsonList = jsonDecode(jsonString);
      
      _tasks.clear();
      
      for (var json in jsonList) {
        final id = json['id'];
        final title = json['title'];
        final priority = Priority.values.firstWhere((p) => p.name == json['priority']);
        final isCompleted = json['isCompleted'] ?? false;
        
        if (json['type'] == 'urgent') {
          _tasks.add(UrgentTask(
            id: id,
            title: title,
            priority: priority,
            deadline: DateTime.parse(json['deadline']),
            isCompleted: isCompleted,
          ));
        } else {
          _tasks.add(SimpleTask(
            id: id,
            title: title,
            priority: priority,
            isCompleted: isCompleted,
          ));
        }
      }
    } catch (e) {
      print("Erreur lors de la lecture du fichier : $e");
    }
  }
}
