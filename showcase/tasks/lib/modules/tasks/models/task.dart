/// A single task, as returned by `GET /tasks`.
class Task {
  const Task({
    required this.id,
    required this.userId,
    required this.title,
    required this.completed,
    this.projectId,
    this.projectTitle,
    this.due,
    this.isUrgent = false,
    this.note = '',
  });

  final int id;
  final int userId;
  final String title;
  final bool completed;
  final int? projectId;

  /// The project's name, which the backend adds to each task it returns.
  final String? projectTitle;

  /// The day it is due, at midnight.
  final DateTime? due;
  final bool isUrgent;
  final String note;

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as int,
    userId: json['userId'] as int,
    title: json['title'] as String,
    completed: json['completed'] as bool,
    projectId: json['projectId'] as int?,
    projectTitle: json['projectTitle'] as String?,
    due: DateTime.tryParse(json['due'] as String? ?? ''),
    isUrgent: json['priority'] == 'high',
    note: json['note'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'completed': completed,
    'projectId': projectId,
    'due': due?.toIso8601String(),
    'priority': isUrgent ? 'high' : 'normal',
    'note': note,
  };

  Task copyWith({String? title, bool? completed}) => Task(
    id: id,
    userId: userId,
    title: title ?? this.title,
    completed: completed ?? this.completed,
    projectId: projectId,
    projectTitle: projectTitle,
    due: due,
    isUrgent: isUrgent,
    note: note,
  );

  /// Days from today: 0 is today, negative is in the past.
  int? get daysLeft {
    final due = this.due;
    if (due == null) return null;
    final now = DateTime.now();
    // UTC days are always 24 hours, so a clock change can't shift the count.
    return DateTime.utc(
      due.year,
      due.month,
      due.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  }

  bool get isLate => !completed && (daysLeft ?? 0) < 0;

  /// The heading this task is listed under.
  String get section => switch (daysLeft) {
    null => 'No date',
    < 0 => 'Earlier',
    0 => 'Today',
    1 => 'Tomorrow',
    < 7 => 'This week',
    _ => 'Later',
  };

  String get dueLabel {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final due = this.due;
    return switch (daysLeft) {
      null => 'No date',
      -1 => 'Yesterday',
      0 => 'Today',
      1 => 'Tomorrow',
      > 1 && < 7 => days[due!.weekday - 1],
      _ => '${due!.day} ${months[due.month - 1]}',
    };
  }
}
