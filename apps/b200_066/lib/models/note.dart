class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  String title;
  String body;
  DateTime createdAt;
}
