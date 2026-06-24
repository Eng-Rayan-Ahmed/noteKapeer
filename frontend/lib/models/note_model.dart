class Note {
  String? id;
  String title;
  String description;
  String color;
  DateTime createdAt;

  Note({
    this.id,
    required this.title,
    required this.description,
    required this.color,
    required this.createdAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['_id'] ?? json['id'],
      title: json['title'],
      description: json['description'],
      color: json['color'] ?? '#FFFFFF',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'color': color,
    };
  }
}