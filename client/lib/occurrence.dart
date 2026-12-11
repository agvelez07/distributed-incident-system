class Occurrence {
  final int id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String status;
  final DateTime addedAt;
  final String? responsible;

  Occurrence({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.addedAt,
    this.responsible,
  });

  factory Occurrence.fromJson(Map<String, dynamic> json) {
    return Occurrence(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      priority: json['priority'] as String,
      status: json['status'] as String,
      addedAt: DateTime.parse(json['added_at'] as String),
      responsible: json['responsible'] as String?,
    );
  }
}

class Summary {
  final int total;
  final int open;
  final int processing;
  final int completed;

  Summary({
    required this.total,
    required this.open,
    required this.processing,
    required this.completed,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      total: json['total'] as int,
      open: json['open'] as int,
      processing: json['processing'] as int,
      completed: json['completed'] as int,
    );
  }
}
