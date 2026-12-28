import 'package:ag_flow/ag_flow.dart';

/// The app's backend, in memory: an [ApiProvider] that answers the same
/// requests a real server would.
///
/// `ApiProvider` is an interface, so nothing above it knows there is no
/// network here. To use a real server, change one line in `InitialBinding`:
/// `ApiProvider(baseUrl: 'https://api.example.com')`.
class DemoBackend implements ApiProvider {
  DemoBackend() {
    final now = DateTime.now();
    var id = 1;
    for (final (title, project, dueIn, priority, done, note) in _tasks) {
      _taskRows[id] = {
        'id': id,
        'userId': 1,
        'title': title,
        'projectId': project,
        'due': DateTime(now.year, now.month, now.day + dueIn).toIso8601String(),
        'priority': priority,
        'completed': done,
        'note': note,
      };
      id++;
    }
    for (final (index, (title, description)) in _projects.indexed) {
      _projectRows[index + 1] = {
        'id': index + 1,
        'userId': 1,
        'title': title,
        'description': description,
      };
    }
  }

  final _taskRows = <int, Map<String, dynamic>>{};
  final _projectRows = <int, Map<String, dynamic>>{};
  int _nextId = 1000;

  @override
  Future<AgResponse<D>> send<D>(
    AgRequest request, {
    D Function(Object? json)? decode,
    AgCancelToken? cancelToken,
    void Function(int, int)? onSendProgress,
    void Function(int, int)? onReceiveProgress,
  }) async {
    const latency = Duration(milliseconds: 350);
    await Future<void>.delayed(latency);
    final json = _answer(request);
    return AgResponse<D>(
      statusCode: 200,
      data: decode != null ? decode(json) : json as D,
      headers: const {},
      duration: latency,
    );
  }

  Object? _answer(AgRequest request) {
    final path = request.resolvePath().split('/');
    final isTask = path[1] == 'tasks';
    final rows = isTask ? _taskRows : _projectRows;
    final view = isTask ? _task : _project;
    final id = path.length > 2 ? int.parse(path[2]) : null;
    final body = request.body as Map<String, dynamic>?;

    if (id == null) {
      if (request.method == AgHttpMethod.post) {
        final newId = _nextId++;
        return view(rows[newId] = {...body!, 'id': newId});
      }
      return _page(rows.values.map(view).toList(), request.queryParams);
    }
    final row = rows[id];
    if (row == null) {
      throw const AgApiException(
        message: 'Not found',
        statusCode: 404,
        type: AgApiErrorType.response,
      );
    }
    if (request.method == AgHttpMethod.delete) {
      rows.remove(id);
      return null;
    }
    if (request.method == AgHttpMethod.put) rows[id] = {...row, ...body!, 'id': id};
    return view(rows[id]!);
  }

  List<Map<String, dynamic>> _page(List<Map<String, dynamic>> rows, Map<String, dynamic> query) {
    // Query values may arrive as text, as they do in a real URL.
    int? number(String name) => int.tryParse('${query[name]}');
    final project = number('projectId');
    final found = [
      for (final row in rows)
        if (project == null || row['projectId'] == project) row,
    ];
    if (found.isNotEmpty && found.first.containsKey('due')) {
      found.sort((a, b) => '${a['due']}'.compareTo('${b['due']}'));
    }
    return found.skip(number('offset') ?? 0).take(number('limit') ?? found.length).toList();
  }

  Map<String, dynamic> _task(Map<String, dynamic> row) => {
    ...row,
    'projectTitle': _projectRows[row['projectId']]?['title'],
  };

  Map<String, dynamic> _project(Map<String, dynamic> row) {
    final tasks = _taskRows.values.where((task) => task['projectId'] == row['id']);
    return {
      ...row,
      'taskCount': tasks.length,
      'doneCount': tasks.where((task) => task['completed'] == true).length,
    };
  }

  static const _projects = [
    ('Website refresh', 'A faster home page, clearer pricing, and new customer stories.'),
    ('Mobile app 2.0', 'Offline mode, a simpler sign-in, and the redesigned dashboard.'),
    ('Office move', 'Everything we need before the new space opens in spring.'),
    ('Hiring', 'Two engineers and a designer for the product team.'),
    ('Team offsite', 'Three days by the lake: travel, talks, and one long hike.'),
  ];

  /// Title, project, days from today, priority, done, note.
  static const _tasks = [
    ('Send signed lease to the landlord', 3, -1, 'high', false, 'They need it by email and post.'),
    ('Share interview feedback', 4, -1, 'normal', true, 'Notes are in the candidate folder.'),
    ('Review the new home page draft', 1, 0, 'high', false, 'Check the headline on small phones.'),
    ('Fix sign-in on slow networks', 2, 0, 'high', true, 'Reported by two customers this week.'),
    ('Book the train to the lake', 5, 0, 'normal', true, 'Eleven seats, morning departure.'),
    ('Call the furniture supplier', 3, 0, 'normal', false, 'Ask about the standing desks.'),
    ('Reply to design candidates', 4, 0, 'normal', true, 'Three portfolios are waiting.'),
    ('Write the pricing page copy', 1, 1, 'normal', true, 'Two plans, one short table.'),
    ('Test offline mode on a train', 2, 1, 'high', false, 'Tunnels are the best test there is.'),
    ('Plan the first evening', 5, 1, 'normal', false, 'Dinner for eleven, two vegetarians.'),
    ('Interview Priya, 2 pm', 4, 2, 'high', false, 'Focus on system design.'),
    (
      'Pick photos for customer stories',
      1,
      2,
      'normal',
      true,
      'Landscape, at least 2000 px wide.',
    ),
    ('Order network equipment', 3, 3, 'normal', true, 'Delivery takes ten days.'),
    ('Update the app store screenshots', 2, 3, 'normal', true, 'Light and dark, five of each.'),
    ('Choose the hiking route', 5, 4, 'normal', false, 'Under four hours, with a lunch stop.'),
    ('Measure home page speed', 1, 5, 'normal', true, 'Compare with last month.'),
    ('Draft the engineer job post', 4, 5, 'normal', true, 'Keep it under one page.'),
    ('Hire a moving company', 3, 6, 'high', false, 'Get three quotes.'),
    ('Send the beta to 50 testers', 2, 7, 'high', false, 'Include the feedback form.'),
    ('Collect talk ideas', 5, 8, 'normal', false, 'Ten minutes each, any topic.'),
    ('Launch the new website', 1, 10, 'high', false, 'Tuesday morning, not Friday.'),
    ('Hand over the old keys', 3, 14, 'normal', false, 'Take meter photos first.'),
    ('Release version 2.0', 2, 15, 'high', false, 'Roll out to ten percent first.'),
    ('Make job offers', 4, 16, 'high', false, 'Agree on start dates.'),
  ];
}
