import 'package:ag_flow/ag_flow.dart';

/// One record with no id, so its methods take none and it lists no action
/// mixins. The bodies below are yours: a starting point written with `get`
/// and `put`, so change any of them freely when the backend does something
/// unusual.
///
/// Replace `dynamic` with your real model type.
class ProfileService extends AgBaseService {
  ProfileService(super.apiProvider);

  // TODO: point this at a real endpoint declared in core/endpoints.dart.
  AgEndpoint get endpoint =>
      throw UnimplementedError('ProfileService.endpoint');

  // TODO: replace `dynamic` with your model type, then decode/encode it.
  dynamic fromJson(Map<String, dynamic> json) =>
      throw UnimplementedError('ProfileService.fromJson');

  Map<String, dynamic> toJson(dynamic item) =>
      throw UnimplementedError('ProfileService.toJson');

  Future<dynamic> retrieve() =>
      get(endpoint, decode: (json) => fromJson(json! as Map<String, dynamic>));

  Future<dynamic> update(dynamic item) => put(
    endpoint,
    body: toJson(item),
    decode: (json) => fromJson(json! as Map<String, dynamic>),
  );
}
