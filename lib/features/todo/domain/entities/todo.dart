class Todo {
  final int id;
  final String title;
  final bool isCompleted;
  final DateTime dueAt;
  final String category;

  const Todo({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.dueAt,
    required this.category,
  });
}
