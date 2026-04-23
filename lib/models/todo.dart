class Todo {
  Todo({required this.title, this.isDone = false});

  final String title;
  bool isDone;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'title': title, 'isDone': isDone};
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      title: (json['title'] ?? '').toString(),
      isDone: json['isDone'] == true,
    );
  }
}
