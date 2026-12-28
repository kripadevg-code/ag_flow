import 'package:ag_flow/ag_flow.dart';

/// All API endpoint definitions for the Tasks showcase.
///
/// Grouped by backend domain, not by frontend module hierarchy
/// (ag_endpoint_rules.md §2, §5).
///
/// `DemoBackend` answers them in memory; a real server would use the same
/// paths.
///
/// Every Service declares which endpoints it needs by referencing these
/// constants — it never constructs a URL itself.
abstract class TaskEndpoints {
  static const tasks = AgEndpoint(
    '/tasks',
    methods: {AgHttpMethod.get, AgHttpMethod.post},
  );
  static const taskById = AgEndpoint(
    '/tasks/{id}',
    methods: {AgHttpMethod.get, AgHttpMethod.put, AgHttpMethod.delete},
  );
}

abstract class ProjectEndpoints {
  static const projects = AgEndpoint(
    '/projects',
    methods: {AgHttpMethod.get, AgHttpMethod.post},
  );
  static const projectById = AgEndpoint(
    '/projects/{id}',
    methods: {AgHttpMethod.get, AgHttpMethod.put, AgHttpMethod.delete},
  );
}
