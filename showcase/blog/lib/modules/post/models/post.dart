/// A story, as returned by `GET https://dummyjson.com/posts`.
class Post {
  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.tags = const [],
    this.likes = 0,
  });

  final int id;
  final int userId;
  final String title;
  final String body;
  final List<String> tags;
  final int likes;

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'] as int,
    userId: json['userId'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
    tags: (json['tags'] as List<Object?>? ?? const []).cast<String>(),
    // A story that was just created comes back without reactions.
    likes: (json['reactions'] as Map<String, dynamic>?)?['likes'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'title': title,
    'body': body,
    'tags': tags,
  };

  Post copyWith({String? title, String? body}) => Post(
    id: id,
    userId: userId,
    title: title ?? this.title,
    body: body ?? this.body,
    tags: tags,
    likes: likes,
  );

  /// The backend has no pictures, so each story gets a stock photo of its
  /// own, always the same one.
  String get coverUrl => 'https://picsum.photos/seed/story-$id/900/600';

  /// At about 200 words a minute, and never less than one.
  int get minutesToRead => (body.split(' ').length / 200).ceil().clamp(1, 99);

  String get topic => tags.isEmpty ? 'story' : tags.first;
}
