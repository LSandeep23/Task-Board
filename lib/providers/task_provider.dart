import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  static const _storageKey = 'taskboard_tasks';
  final _uuid = const Uuid();
  List<Task> _tasks = [];
  String _searchQuery = '';
  TaskPriority? _filterPriority;

  List<Task> get allTasks => _tasks;
  String get searchQuery => _searchQuery;
  TaskPriority? get filterPriority => _filterPriority;

  TaskProvider() {
    _loadTasks();
  }

  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((t) {
      final matchesStatus = t.status == status;
      final matchesSearch = _searchQuery.isEmpty ||
          t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.tags.any(
            (tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()),
          );
      final matchesPriority =
          _filterPriority == null || t.priority == _filterPriority;
      return matchesStatus && matchesSearch && matchesPriority;
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        final priorityCompare = b.priority.index.compareTo(a.priority.index);
        if (priorityCompare != 0) return priorityCompare;
        if (a.dueDate != null && b.dueDate != null) {
          return a.dueDate!.compareTo(b.dueDate!);
        }
        if (a.dueDate != null) return -1;
        if (b.dueDate != null) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });
  }

  Map<TaskStatus, int> get taskCounts {
    final counts = <TaskStatus, int>{};
    for (final status in TaskStatus.values) {
      counts[status] = _tasks.where((t) => t.status == status).length;
    }
    return counts;
  }

  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get totalCount => _tasks.length;

  double get overallProgress =>
      totalCount == 0 ? 0.0 : completedCount / totalCount;

  int get overdueCount {
    final now = DateTime.now();
    return _tasks
        .where(
          (t) =>
              t.dueDate != null && t.dueDate!.isBefore(now) && !t.isCompleted,
        )
        .length;
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterPriority(TaskPriority? priority) {
    _filterPriority = priority;
    notifyListeners();
  }

  void addTask({
    required String title,
    String description = '',
    TaskPriority priority = TaskPriority.medium,
    TaskStatus status = TaskStatus.todo,
    DateTime? dueDate,
    List<String>? tags,
  }) {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      priority: priority,
      status: status,
      dueDate: dueDate,
      tags: tags ?? [],
    );
    _tasks.add(task);
    _saveTasks();
    notifyListeners();
  }

  void updateTask(Task updated) {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _tasks[index] = updated;
      _saveTasks();
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveTasks();
    notifyListeners();
  }

  void toggleComplete(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      final willComplete = !task.isCompleted;
      _tasks[index] = task.copyWith(
        isCompleted: willComplete,
        status: willComplete ? TaskStatus.done : TaskStatus.todo,
      );
      _saveTasks();
      notifyListeners();
    }
  }

  void moveTask(String id, TaskStatus newStatus) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        status: newStatus,
        isCompleted: newStatus == TaskStatus.done,
      );
      _saveTasks();
      notifyListeners();
    }
  }

  void clearCompleted() {
    _tasks.removeWhere((task) => task.isCompleted);
    _saveTasks();
    notifyListeners();
  }

  void restoreSamples() {
    _seedSampleData();
  }

  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data != null) {
        _tasks = Task.decodeList(data);
        notifyListeners();
      } else {
        _tasks = [];
        notifyListeners();
      }
    } catch (_) {
      _tasks = [];
      notifyListeners();
    }
  }

  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, Task.encodeList(_tasks));
    } catch (_) {}
  }

  void _seedSampleData() {
    final now = DateTime.now();
    _tasks = [
      Task(
        id: _uuid.v4(),
        title: 'Design new landing page',
        description:
            'Create wireframes and high-fidelity mockups for the revamped homepage',
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        dueDate: now.add(const Duration(days: 3)),
        tags: ['design', 'ui'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Fix authentication bug',
        description:
            'Users are getting logged out unexpectedly on mobile browsers',
        priority: TaskPriority.critical,
        status: TaskStatus.todo,
        dueDate: now.add(const Duration(days: 1)),
        tags: ['bug', 'auth'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Write API documentation',
        description: 'Document all REST endpoints with examples',
        priority: TaskPriority.medium,
        status: TaskStatus.todo,
        dueDate: now.add(const Duration(days: 7)),
        tags: ['docs'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Setup CI/CD pipeline',
        description: 'Automate testing and deployment using GitHub Actions',
        priority: TaskPriority.high,
        status: TaskStatus.review,
        dueDate: now.add(const Duration(days: 2)),
        tags: ['devops'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Migrate database schema',
        description: 'Run migrations for the new user preferences table',
        priority: TaskPriority.medium,
        status: TaskStatus.done,
        isCompleted: true,
        tags: ['backend', 'db'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Update dependencies',
        description: 'Upgrade all npm packages to latest stable versions',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        isCompleted: true,
        tags: ['maintenance'],
      ),
    ];
    _saveTasks();
    notifyListeners();
  }
}
