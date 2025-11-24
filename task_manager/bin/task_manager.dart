import 'dart:io';

import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:task_manager/storage.dart';
import 'package:task_manager/result.dart';

// Main entry point for Task Manager application
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

// Main application logic
Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');
  
  print('\n╔════════════════════════════════════════════════════════════════╗');
  print('║           📋 TASK MANAGER - FEATURE DEMONSTRATION 📋           ║');
  print('╚════════════════════════════════════════════════════════════════╝');
  
  print('\n➕ 1. Testing Add Task');
  print('─' * 62);
  
  // Add tasks
  manager.addTaskSafe(
    Task(id: '1', title: 'Learn Dart', description: 'Master the basics')
  ).onSuccess((task) => print('✅ Added: "${task.title}"'));
  
  manager.addTaskSafe(
    Task(id: '2', title: 'Learn Generics', dueDate: DateTime.now().add(Duration(days: 3)))
  ).onSuccess((task) => print('✅ Added: "${task.title}"'));
  
  manager.addTaskSafe(
    Task(id: '3', title: 'Practice Async Programming', description: 'Learn Future and await')
  ).onSuccess((task) => print('✅ Added: "${task.title}"'));
  
  print('\n🔍 2. Testing Find Task by Title');
  print('─' * 62);
  
  final searchResults = manager.findTasksByTitle('Learn');
  print('🎯 Found ${searchResults.length} tasks with "Learn":');
  for (var task in searchResults) {
    print('   📌 ${task.title}');
  }
  
  print('\n✏️  3. Testing Edit Task');
  print('─' * 62);
  
  manager.editTaskSafe(
    '1',
    title: 'Learn Dart Advanced',
    description: 'Master async/await and generics'
  ).onSuccess((task) => print('✅ Updated: "${task.title}"'));
  
  print('\n📖 4. Testing Find Task by ID');
  print('─' * 62);
  
  manager.findTaskSafe('1').onSuccess((task) {
    print('✅ Task Details:');
    print('   🆔  ID:          ${task.id}');
    print('   📝  Title:       ${task.title}');
    print('   📄  Description: ${task.description}');
    print('   📅  Due Date:    ${task.dueDate?.toString().split('.')[0] ?? "No date"}');
    print('   ✓  Completed:    ${task.isCompleted ? "Yes" : "No"}');
  });
  
  print('\n🗑️  5. Testing Delete Task');
  print('─' * 62);
  
  manager.removeTaskSafe('3').onSuccess((message) {
    print('✅ $message');
  });
  
  print('\n📊 6. Displaying All Tasks');
  print('─' * 62);
  
  print('📦 Total tasks: ${manager.allTasks.length}');
  for (var task in manager.allTasks) {
    final status = task.isCompleted ? '✓' : '○';
    print('   [$status] [${task.id}] ${task.title}');
  }
  
  print('\n💾 7. Testing Save to JSON');
  print('─' * 62);
  
  final saveResult = await storage.saveTasksSafe(manager);
  saveResult.onSuccess((message) => print('✅ $message'));
  saveResult.onFailure((error) => print('❌ $error'));
  
  print('\n📂 8. Testing Load from JSON');
  print('─' * 62);
  
  final loadResult = await storage.loadTasksSafe();
  loadResult.onSuccess((loadedManager) {
    print('✅ Loaded ${loadedManager.allTasks.length} tasks from file');
    print('   Tasks in file:');
    for (var task in loadedManager.allTasks) {
      print('   ✓ ${task.title}');
    }
  });
  loadResult.onFailure((error) => print('❌ $error'));
  
  print('\n╔════════════════════════════════════════════════════════════════╗');
  print('║                   ✨ Demo Complete! ✨                        ║');
  print('╚════════════════════════════════════════════════════════════════╝\n');
}