import 'dart:convert';

enum TaskPriority { low, medium, high, critical }

enum TaskStatus { todo, inProgress, review, done }

extension TaskPriorityExt on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.critical:
        return 'Critical';
    }
  }
}

extension TaskStatusExt on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.review:
        return 'Review';
      case TaskStatus.done:
        return 'Done';
    }
  }
}

class Task {
  final String id;
  String title;
  String description;
  TaskPriority priority;
  TaskStatus status;
  DateTime? dueDate;
  DateTime createdAt;
  List<String> tags;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    this.dueDate,
    DateTime? createdAt,
    List<String>? tags,
    this.isCompleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        tags = tags ?? [];

  Task copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? dueDate,
    List<String>? tags,
    bool? isCompleted,
    bool clearDueDate = false,
  }) {
    final nextStatus = status ?? this.status;
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: nextStatus,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt,
      tags: tags ?? this.tags,
      isCompleted: isCompleted ?? nextStatus == TaskStatus.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'priority': priority.index,
        'status': status.index,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'tags': tags,
        'isCompleted': isCompleted,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    final statusIndex = (json['status'] as num?)?.toInt() ?? 0;
    final priorityIndex = (json['priority'] as num?)?.toInt() ?? 1;
    final status =
        TaskStatus.values[statusIndex.clamp(0, TaskStatus.values.length - 1)];
    return Task(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled task',
      description: json['description'] as String? ?? '',
      priority: TaskPriority
          .values[priorityIndex.clamp(0, TaskPriority.values.length - 1)],
      status: status,
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'] as String)
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      tags: List<String>.from(json['tags'] as List? ?? const []),
      isCompleted: json['isCompleted'] as bool? ?? status == TaskStatus.done,
    );
  }

  static String encodeList(List<Task> tasks) =>
      jsonEncode(tasks.map((task) => task.toJson()).toList());

  static List<Task> decodeList(String source) => (jsonDecode(source) as List)
      .map((json) => Task.fromJson(Map<String, dynamic>.from(json as Map)))
      .toList();
}
