class Note {
  final String id;
  String title;
  String content;
  String category;
  DateTime createdAt;
  DateTime updatedAt;
  bool isSynced;

  Note({
    required this.id,
    required this.title,
    required this.content,
    this.category = 'General',
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isSynced = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Create from local JSON (SharedPreferences)
  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        category: json['category'] as String? ?? 'General',
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        isSynced: json['isSynced'] as bool? ?? false,
      );

  /// Convert to local JSON for SharedPreferences
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isSynced': isSynced,
      };

  /// Convert to Firestore-compatible map (Timestamps created in the service)
  Map<String, dynamic> toFirestore() => {
        'title': title,
        'content': content,
        'category': category,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  Note copyWith({
    String? title,
    String? content,
    String? category,
    DateTime? updatedAt,
    bool? isSynced,
  }) =>
      Note(
        id: id,
        title: title ?? this.title,
        content: content ?? this.content,
        category: category ?? this.category,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isSynced: isSynced ?? this.isSynced,
      );
}
