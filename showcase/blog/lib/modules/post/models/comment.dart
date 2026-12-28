/// A reader's comment, as returned by
/// `GET https://dummyjson.com/posts/{id}/comments`.
class Comment {
  const Comment({
    required this.id,
    required this.author,
    required this.body,
    required this.likes,
  });

  final int id;
  final String author;
  final String body;
  final int likes;

  factory Comment.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return Comment(
      id: json['id'] as int,
      author: user['fullName'] as String,
      body: json['body'] as String,
      likes: json['likes'] as int? ?? 0,
    );
  }
}
