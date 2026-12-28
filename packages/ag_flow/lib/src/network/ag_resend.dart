import 'package:dio/dio.dart';

/// Sends [options] again through [dio].
///
/// A multipart body is a stream that the first send used up, so it is cloned:
/// without that, an upload fails here with "FormData has already been
/// finalized" instead of being re-sent.
Future<Response<dynamic>> resend(Dio dio, RequestOptions options) {
  final data = options.data;
  if (data is FormData) options.data = data.clone();
  return dio.fetch<dynamic>(options);
}
