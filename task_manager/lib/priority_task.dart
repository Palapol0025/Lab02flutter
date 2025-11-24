import 'task.dart';

// Priority task with priority level
class PriorityTask extends Task {
  // Priority levels: 1 (highest) to 3 (lowest)
  final int priority;
  
  PriorityTask({
    required super.id,
    required super.title,
    super.description,
    super.dueDate,
    super.isCompleted,
    this.priority = 2, // Default medium priority
  }) : assert(priority >= 1 && priority <= 3, 
              'Priority must be between 1 and 3');
  
  // Get priority label
  String get priorityLabel {
    switch (priority) {
      case 1: return 'High';
      case 2: return 'Medium';
      case 3: return 'Low';
      default: return 'Unknown';
    }
  }
  
  @override
  String toString() {
    return '${super.toString()} [Priority: $priorityLabel]';
  }
}
