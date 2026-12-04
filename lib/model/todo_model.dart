
import 'todo_model.dart';

class Todo {
  late String title;
  String? description;
  DateTime? dateTime;
  bool? isCompleted;

  Todo({
    required this.title,
    this.description,
    this.isCompleted = false,
    DateTime? dateTime,
  }) : dateTime = dateTime ?? DateTime.now();

  Todo.fromMap(Map<String, dynamic> todoMap) {
    title = todoMap['title'] ?? '';
    description = todoMap['description'];

    dateTime = todoMap['dateTime'] != null
        ? DateTime.parse(todoMap['dateTime'])
        : DateTime.now();

    isCompleted = todoMap['isCompleted'] ?? false;
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dateTime': dateTime?.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }
}
