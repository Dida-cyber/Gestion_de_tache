import 'dart:io';
import 'package:test/test.dart';
import 'package:gestion_de_tache/models/task.dart';
import 'package:gestion_de_tache/models/priority.dart';
import 'package:gestion_de_tache/repositories/task_repository.dart';
import 'package:gestion_de_tache/exceptions/task_exceptions.dart';

void main() {
  const testFilePath = 'test_tasks.json';
  late TaskRepository repository;

  setUp(() {
    repository = TaskRepository(filePath: testFilePath);
  });

  tearDown(() {
    final file = File(testFilePath);
    if (file.existsSync()) {
      file.deleteSync();
    }
  });

  group('TaskRepository Tests', () {
    test('1. Ajouter une tâche', () {
      final task = SimpleTask(id: '1', title: 'Acheter du pain', priority: Priority.medium);
      
      repository.add(task);
      final tasks = repository.getAll();
      
      expect(tasks.length, 1);
      expect(tasks.first.title, 'Acheter du pain');
    });

    test('2. Marquer comme terminée', () {
      final task = SimpleTask(id: '1', title: 'Coder en Dart', priority: Priority.high);
      repository.add(task);
      
      final savedTask = repository.getById('1');
      savedTask.markAsCompleted();
      repository.save();

      final loadedTask = repository.getById('1');
      expect(loadedTask.isCompleted, true);
    });

    test('3. Supprimer une tâche', () {
      final task = SimpleTask(id: '1', title: 'Tâche à supprimer', priority: Priority.low);
      repository.add(task);
      
      repository.remove('1');
      final tasks = repository.getAll();
      
      expect(tasks.isEmpty, true);
    });

    test('4. Supprimer une tâche inexistante lève une exception', () {
      expect(() => repository.remove('999'), throwsA(isA<TaskNotFoundException>()));
    });

    test('5. Sauvegarde de la date limite', () {
      final deadline = DateTime(2025, 12, 31);
      final task = UrgentTask(id: '2', title: 'Projet Dart', priority: Priority.high, deadline: deadline);
      
      repository.add(task);
      
      final newRepository = TaskRepository(filePath: testFilePath);
      final loadedTask = newRepository.getById('2') as UrgentTask;
      
      expect(loadedTask.title, 'Projet Dart');
      expect(loadedTask.deadline, deadline);
    });
  });
}
