import 'task.dart';
import 'exceptions.dart';
import 'result.dart';

// Manages collection of tasks
class TaskManager {
  // Private list of tasks - only accessible within class
  final List<Task> _tasks = [];
  
  // Private map for quick task lookup by ID
  final Map<String, Task> _taskMap = {};
  
  // Set of task IDs for uniqueness checking
  final Set<String> _taskIds = {};
  
  // Getter for all tasks - returns unmodifiable list
  List<Task> get allTasks => List.unmodifiable(_tasks);
  
  // Getter for pending tasks only
  List<Task> get pendingTasks => 
      _tasks.where((task) => !task.isCompleted).toList();
  
  // Getter for completed tasks only
  List<Task> get completedTasks => 
      _tasks.where((task) => task.isCompleted).toList();
  
  // Add a new task
  bool addTask(Task task) {
    // Check if task ID already exists
    if (_taskIds.contains(task.id)) {
      return false; // Task ID must be unique
    }
    
    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
    return true;
  }
  
  // Find task by ID - returns null if not found
  Task? findTaskById(String id) {
    return _taskMap[id];
  }
  
  // Remove task by ID
  bool removeTask(String id) {
    final task = _taskMap[id];
    if (task == null) {
      return false;
    }
    
    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
    return true;
  }
  
  // Get tasks due within specified days
  List<Task> getTasksDueWithin(int days) {
    final deadline = DateTime.now().add(Duration(days: days));
    return _tasks.where((task) {
      final due = task.dueDate;
      return due != null && 
             due.isBefore(deadline) && 
             !task.isCompleted;
    }).toList();
  }
  
  // Count tasks by status
  Map<String, int> getTaskStats() {
    return {
      'total': _tasks.length,
      'pending': pendingTasks.length,
      'completed': completedTasks.length,
      'overdue': _tasks.where((t) => t.isOverdue()).length,
    };
  }
  
  // Count tasks by Due Date
  Map<String, int> getTasksByDueDate() {
    final Map<String, int> dueDateCounts = {};
    for (var task in _tasks) {
      final due = task.dueDate;
      final key = due != null ? due.toLocal().toString().split(' ')[0] : 'No due date';
      dueDateCounts[key] = (dueDateCounts[key] ?? 0) + 1;
    }
    return dueDateCounts;
  }
  
  // Add task with exception on duplicate
  void addTaskOrThrow(Task task) {
    if (_taskIds.contains(task.id)) {
      throw DuplicateTaskException(task.id);
    }
    
    // Validate task data
    if (task.title.trim().isEmpty) {
      throw InvalidTaskDataException(
        'title', 
        'Title cannot be empty'
      );
    }
    
    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
  }
  
  // Remove task with exception if not found
  void removeTaskOrThrow(String id) {
    if (!_taskIds.contains(id)) {
      throw TaskNotFoundException(id);
    }
    
    final task = _taskMap[id]!;
    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
  }

  // Get task with exception if not found
  Task getTaskOrThrow(String id) {
    final task = _taskMap[id];
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    return task;
  }
  
  // Add task returning Result
  Result<Task> addTaskSafe(Task task) {
    try {
      if (_taskIds.contains(task.id)) {
        return Failure(
          'Task with ID "${task.id}" already exists'
        );
      }
      
      if (task.title.trim().isEmpty) {
        return Failure('Task title cannot be empty');
      }
      
      _tasks.add(task);
      _taskMap[task.id] = task;
      _taskIds.add(task.id);
      return Success(task);
    } catch (e) {
      return Failure('Failed to add task: $e');
    }
  }

  // Remove task returning Result
  Result<String> removeTaskSafe(String id) {
    try {
      if (!_taskIds.contains(id)) {
        return Failure('Task with ID "$id" not found');
      }
      
      final task = _taskMap[id]!;
      _tasks.remove(task);
      _taskMap.remove(id);
      _taskIds.remove(id);
      return Success('Task removed successfully');
    } catch (e) {
      return Failure('Failed to remove task: $e');
    }
  }
  
  // Find task returning Result
  Result<Task> findTaskSafe(String id) {
    final task = _taskMap[id];
    if (task == null) {
      return Failure('Task with ID "$id" not found');
    }
    return Success(task);
  }
  
  // Find tasks by title (case-insensitive search)
  List<Task> findTasksByTitle(String title) {
    final searchTerm = title.toLowerCase().trim();
    if (searchTerm.isEmpty) {
      return [];
    }
    return _tasks
        .where((task) => task.title.toLowerCase().contains(searchTerm))
        .toList();
  }
  
  // Edit task by ID returning Result
  Result<Task> editTaskSafe(String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    try {
      final task = _taskMap[id];
      if (task == null) {
        return Failure('Task with ID "$id" not found');
      }
      
      // Validate title if provided
      if (title != null && title.trim().isEmpty) {
        return Failure('Task title cannot be empty');
      }
      
      // Update fields
      if (title != null) task.title = title;
      if (description != null) task.description = description;
      if (dueDate != null) task.dueDate = dueDate;
      if (isCompleted != null) task.isCompleted = isCompleted;
      
      return Success(task);
    } catch (e) {
      return Failure('Failed to edit task: $e');
    }
  }
  
  // Convert tasks to JSON format for storage
  List<Map<String, dynamic>> tasksToJson() {
    return _tasks.map((task) => {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'dueDate': task.dueDate?.toIso8601String(),
      'isCompleted': task.isCompleted,
    }).toList();
  }
  
  // Create tasks from JSON format
  void loadFromJson(List<Map<String, dynamic>> jsonList) {
    _tasks.clear();
    _taskMap.clear();
    _taskIds.clear();
    
    for (var json in jsonList) {
      try {
        final task = Task(
          id: json['id'] as String,
          title: json['title'] as String,
          description: json['description'] as String? ?? '',
          dueDate: json['dueDate'] != null
              ? DateTime.parse(json['dueDate'] as String)
              : null,
          isCompleted: json['isCompleted'] as bool? ?? false,
        );
        addTask(task);
      } catch (e) {
        print('Error loading task from JSON: $e');
      }
    }
  }
  
}