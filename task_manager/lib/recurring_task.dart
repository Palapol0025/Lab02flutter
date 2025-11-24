import 'task.dart';

// Recurring task that repeats periodically
class RecurringTask extends Task {
  // Recurrence interval in days
  final int intervalDays;
  
  // Last completion date
  DateTime? lastCompleted;
  
  RecurringTask({
    required super.id,
    required super.title,
    super.description,
    super.dueDate,
    super.isCompleted,
    required this.intervalDays,
    this.lastCompleted,
  }) : assert(intervalDays > 0, 
              'Interval must be positive');
  
  // Calculate next due date
  DateTime? getNextDueDate() {
    final last = lastCompleted ?? dueDate;
    if (last == null) return null;
    return last.add(Duration(days: intervalDays));
  }
  
  @override
  void complete() {
    super.complete();
    lastCompleted = DateTime.now();
    // Reset for next occurrence
    isCompleted = false;
    dueDate = getNextDueDate();
  }
  
  @override
  String toString() {
    return '${super.toString()} [Repeats every $intervalDays days]';
  }
}
