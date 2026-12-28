/// A project and how much of it is done, as returned by `GET /projects`.
class Project {
  const Project({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.taskCount = 0,
    this.doneCount = 0,
  });

  final int id;
  final int userId;
  final String title;
  final String description;
  final int taskCount;
  final int doneCount;

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as int,
    userId: json['userId'] as int,
    title: json['title'] as String,
    description: json['description'] as String,
    taskCount: json['taskCount'] as int? ?? 0,
    doneCount: json['doneCount'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'description': description,
  };

  Project copyWith({String? title, String? description}) => Project(
    id: id,
    userId: userId,
    title: title ?? this.title,
    description: description ?? this.description,
    taskCount: taskCount,
    doneCount: doneCount,
  );

  /// From 0 to 1; a project without tasks is at 0.
  double get progress => taskCount == 0 ? 0 : doneCount / taskCount;

  String get progressLabel =>
      taskCount == 0 ? 'No tasks yet' : '$doneCount of $taskCount tasks done';
}
