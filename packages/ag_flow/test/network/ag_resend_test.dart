import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ag_flow/ag_flow.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reads each body and answers the statuses in [statuses], one per request.
class _Backend implements HttpClientAdapter {
  _Backend(this.statuses);

  final List<int> statuses;
  final List<String> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) await requestStream.forEach(bytes.addAll);
    bodies.add(utf8.decode(bytes));
    return ResponseBody.fromString(
      '{}',
      statuses[bodies.length - 1],
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Auth extends AgAuth {
  String token = 'old';

  @override
  String readToken() => token;

  @override
  bool refreshToken() {
    token = 'new';
    return true;
  }
}

const _upload = AgEndpoint('/files', methods: {AgHttpMethod.post, AgHttpMethod.put});

void main() {
  late File file;

  setUp(() {
    file = File('${Directory.systemTemp.createTempSync('ag_resend_').path}/note.txt')
      ..writeAsStringSync('file content');
  });
  tearDown(() => file.parent.deleteSync(recursive: true));

  Future<List<String>> upload(
    AgHttpMethod method,
    List<int> statuses, {
    AgAuth? auth,
  }) async {
    final backend = _Backend(statuses);
    final api = DioApiProvider(
      baseUrl: 'https://api.test',
      auth: auth,
      retryPolicy: const AgRetryPolicy(backoff: Duration.zero),
      logOptions: const AgLogOptions(enabled: false),
    );
    api.debugDio.httpClientAdapter = backend;
    await api.send<Object?>(
      AgRequest(
        endpoint: _upload,
        method: method,
        formFields: {'name': 'note'},
        formFiles: [AgFormFile(fieldName: 'file', filePath: file.path)],
      ),
    );
    return backend.bodies;
  }

  test('an upload is sent whole again after a token refresh', () async {
    final auth = _Auth();
    addTearDown(auth.dispose);
    final bodies = await upload(AgHttpMethod.post, [401, 200], auth: auth);
    expect(bodies, everyElement(allOf(contains('file content'), contains('note'))));
    expect(bodies, hasLength(2));
  });

  test('an upload is sent whole on every retry', () async {
    final bodies = await upload(AgHttpMethod.put, [503, 503, 200]);
    expect(bodies, everyElement(contains('file content')));
    expect(bodies, hasLength(3));
  });
}
