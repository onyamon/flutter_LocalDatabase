class Note {

  final int? id;
  final String title;
  final String content;
  final String createdAt;
  final String deadline;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.deadline,
  });

  Map<String, dynamic> toMap() {

    return {
      'id': id,
      'title': title,
      'content': content,
      'created_at': createdAt,
      'deadline': deadline,
    };

  }

  factory Note.fromMap(Map<String, dynamic> map) {

    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdAt: map['created_at'],
      deadline: map['deadline'],
    );

  }

}