# Gestionnaire de Tâches CLI (Dart)

Une application complète en ligne de commande (CLI) écrite en Dart pur pour gérer vos tâches quotidiennes. Ce projet a été réalisé pour démontrer la maîtrise des concepts orientés objet en Dart.

## Fonctionnalités
- **Ajouter des tâches** (simples ou urgentes avec date limite).
- **Gérer la priorité** (Basse, Moyenne, Haute).
- **Lister et trier** les tâches (par ordre d'ajout ou par priorité).
- **Marquer une tâche comme terminée**.
- **Supprimer une tâche**.
- **Sauvegarde automatique** en local via un fichier JSON (`tasks.json`).

## Structure du Projet (Couches)

Le code est organisé en différentes couches (architecture claire et modulaire) situées dans le dossier `lib/` :

- **`models/` (Les Modèles de Données)** : Représentent les objets de notre application. On y trouve la classe de base `Task` ainsi que `SimpleTask` et `UrgentTask`. Cette couche s'assure que la structure des données est solide (utilisation de l'héritage et de l'énumération `Priority`).
- **`repositories/` (L'Accès aux Données)** : C'est le gestionnaire de stockage. Le `TaskRepository` implémente une interface générique `Repository<T>`. Son rôle unique est de sauvegarder et charger les données depuis le fichier JSON, séparant ainsi la logique de sauvegarde du reste de l'application.
- **`cli/` (L'Interface Utilisateur)** : Contient `cli_app.dart` qui gère les interactions avec l'utilisateur dans le terminal (affichage du menu, lecture des saisies clavier). Cette couche fait le pont : elle demande des informations à l'utilisateur et donne des ordres au *repository*, sans jamais manipuler le fichier JSON elle-même.
- **`exceptions/` (Gestion des Erreurs)** : Contient nos erreurs sur-mesure (ex: `TaskNotFoundException`) pour gérer proprement les cas où l'utilisateur fait une action impossible, évitant ainsi un crash de l'application.

## Architecture Technique
Ce projet met en pratique les concepts clés de la POO :
- **Classes Abstraites et Héritage** (`Task` -> `SimpleTask` / `UrgentTask`).
- **Interfaces** (`JsonSerializable`, `Repository<T>`).
- **Génériques** pour la gestion de la persistance (`Repository<Task>`).
- **Exceptions Personnalisées** pour une gestion d'erreur robuste.

## Prérequis
- [Dart SDK](https://dart.dev/get-dart) installé sur votre machine.

## Lancer l'application
Ouvrez un terminal à la racine du projet et exécutez la commande suivante :
```bash
dart run
```
Suivez ensuite les instructions du menu interactif à l'écran !

## Lancer les tests unitaires
Le projet contient une suite de 5 tests unitaires vérifiant le bon fonctionnement de la logique métier (`TaskRepository`).
Pour les exécuter, lancez :
```bash
dart test
```
