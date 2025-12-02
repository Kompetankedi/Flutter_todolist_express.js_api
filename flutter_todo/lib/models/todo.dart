class Todo {
  final int? id;
  String task;
  bool isCompleted;
  final int? uid;

  Todo({this.id, required this.task, this.isCompleted = false, this.uid});

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] ?? json['todoId'],
      task: json['task'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      uid: json['uid'] ?? json['userId'],
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'task': task,
    'isCompleted': isCompleted,
    if (uid != null) 'uid': uid,
  };
}
