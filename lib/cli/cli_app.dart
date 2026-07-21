import 'dart:io';

import '../models/task.dart';
import '../models/priority.dart';
import '../repositories/task_repository.dart';
import '../exceptions/task_exceptions.dart';

class CliApp {
  final TaskRepository _repository = TaskRepository();

  void start() {
    print('=================================');
    print('   GESTIONNAIRE DE TÂCHES CLI    ');
    print('=================================');

    bool isRunning = true;
    while (isRunning) {
      _showMenu();
      final choice = stdin.readLineSync();

      switch (choice) {
        case '1':
          _addTask();
          break;
        case '2':
          _listTasks();
          break;
        case '3':
          _markTaskAsCompleted();
          break;
        case '4':
          _removeTask();
          break;
        case '5':
          isRunning = false;
          print("Au revoir !");
          break;
        default:
          print("Choix invalide. Veuillez réessayer.");
      }
    }
  }

  void _showMenu() {
    print('\n--- MENU ---');
    print('1. Ajouter une tâche');
    print('2. Lister toutes les tâches');
    print('3. Marquer une tâche comme terminée');
    print('4. Supprimer une tâche');
    print('5. Quitter');
    stdout.write('Votre choix: ');
  }

  void _addTask() {
    stdout.write("Titre de la tâche : ");
    final title = stdin.readLineSync();
    if (title == null || title.trim().isEmpty) {
      print("Erreur: Le titre ne peut pas être vide.");
      return;
    }

    stdout.write("Priorité (low, medium, high) : ");
    final priorityInput = stdin.readLineSync()?.toLowerCase();
    Priority priority;
    
    switch (priorityInput) {
      case 'low':
        priority = Priority.low;
        break;
      case 'medium':
        priority = Priority.medium;
        break;
      case 'high':
        priority = Priority.high;
        break;
      default:
        // Valeur par défaut si l'entrée est incorrecte
        print("Attention: Priorité non reconnue. 'low' utilisée par défaut.");
        priority = Priority.low;
    }

    stdout.write("Est-ce une tâche urgente avec une date limite ? (o/n) : ");
    final isUrgentInput = stdin.readLineSync()?.toLowerCase();
    
    // Génère un ID basé sur le timestamp actuel
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    if (isUrgentInput == 'o' || isUrgentInput == 'oui') {
      stdout.write("Date limite (format AAAA-MM-JJ) : ");
      final dateInput = stdin.readLineSync();
      try {
        final deadline = DateTime.parse(dateInput!);
        final task = UrgentTask(id: id, title: title, priority: priority, deadline: deadline);
        _repository.add(task);
        print("Tâche urgente ajoutée avec succès ! (ID: $id)");
      } catch (e) {
        print("Erreur: Format de date invalide.");
      }
    } else {
      final task = SimpleTask(id: id, title: title, priority: priority);
      _repository.add(task);
      print("Tâche simple ajoutée avec succès ! (ID: $id)");
    }
  }

  void _listTasks() {
    final tasks = _repository.getAll();
    if (tasks.isEmpty) {
      print("Aucune tâche pour le moment.");
      return;
    }

    stdout.write("Trier par (1: Date d'ajout/ID, 2: Priorité) ? ");
    final sortChoice = stdin.readLineSync();
    
    final sortedTasks = List<Task>.from(tasks);
    
    if (sortChoice == '2') {
      // Trie de high vers low
      sortedTasks.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    }
    
    print("\n--- Liste des tâches ---");
    for (var task in sortedTasks) {
      final status = task.isCompleted ? "[X]" : "[ ]";
      final priority = task.priority.name.toUpperCase();
      
      if (task is UrgentTask) {
        print("$status ID: ${task.id} | Priorité: $priority | Titre: ${task.title} | Échéance: ${task.deadline.toString().split(' ')[0]}");
      } else {
        print("$status ID: ${task.id} | Priorité: $priority | Titre: ${task.title}");
      }
    }
  }

  void _markTaskAsCompleted() {
    stdout.write("Entrez l'ID de la tâche à terminer : ");
    final id = stdin.readLineSync();
    if (id == null || id.isEmpty) return;

    try {
      final task = _repository.getById(id);
      task.markAsCompleted();
      _repository.save(); 
      print("Tâche marquée comme terminée !");
    } on TaskNotFoundException catch (e) {
      print("Erreur : ${e.message}");
    }
  }

  void _removeTask() {
    stdout.write("Entrez l'ID de la tâche à supprimer : ");
    final id = stdin.readLineSync();
    if (id == null || id.isEmpty) return;

    try {
      _repository.remove(id);
      print("Tâche supprimée avec succès !");
    } on TaskNotFoundException catch (e) {
      print("Erreur : ${e.message}");
    }
  }
}
