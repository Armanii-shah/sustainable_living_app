class Article {
  final int id;
  final String title;
  final String content;
  final String category;
  final String? imageUrl;
  final int readingTime;
  final DateTime createdAt;

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.imageUrl,
    required this.readingTime,
    required this.createdAt,
  });

  // Convert JSON from Supabase to Article object
  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int,
      title: json['title'] as String,
      content: json['content'] as String,
      category: json['category'] as String,
      imageUrl: json['image_url'] as String?,
      readingTime: json['reading_time'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Convert Article object to JSON (for saving to database)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'image_url': imageUrl,
      'reading_time': readingTime,
      'created_at': createdAt.toIso8601String(),
    };
  }
}