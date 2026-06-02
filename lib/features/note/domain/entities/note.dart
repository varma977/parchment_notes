class Note {
  final int id;
  final String title;
  final String note;
  final DateTime createdAt;
  final int styleIndex;
  final String category;

  Note({
    required this.id,
    required this.title,
    required this.note,
    required this.createdAt,
    required this.styleIndex,
    required this.category,
  });
}
