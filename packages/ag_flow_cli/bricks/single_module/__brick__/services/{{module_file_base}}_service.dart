import 'package:ag_flow/ag_flow.dart';
{{#has_model}}import 'package:{{app_package_name}}/{{{module_import_path}}}/models/{{model_file_base}}.dart';
{{/has_model}}
/// One record with no id, so its methods take none and it lists no action
/// mixins. The bodies below are yours: a starting point written with `get`
/// and `put`, so change any of them freely when the backend does something
/// unusual.
{{^has_model}}///
/// Replace `dynamic` with your real model type.
{{/has_model}}class {{module_class_prefix}}Service extends AgBaseService {
  {{module_class_prefix}}Service(super.apiProvider);

  // TODO: point this at a real endpoint declared in core/endpoints.dart.
  AgEndpoint get endpoint =>
      throw UnimplementedError('{{module_class_prefix}}Service.endpoint');

{{#has_model}}  {{model_class}} fromJson(Map<String, dynamic> json) =>
      {{model_class}}.fromJson(json);
{{#needs_to_json}}

  Map<String, dynamic> toJson({{model_class}} item) => item.toJson();
{{/needs_to_json}}{{/has_model}}{{^has_model}}  // TODO: replace `dynamic` with your model type, then decode/encode it.
  dynamic fromJson(Map<String, dynamic> json) =>
      throw UnimplementedError('{{module_class_prefix}}Service.fromJson');
{{#needs_to_json}}

  Map<String, dynamic> toJson(dynamic item) =>
      throw UnimplementedError('{{module_class_prefix}}Service.toJson');
{{/needs_to_json}}{{/has_model}}

  Future<{{model_class}}> retrieve() => get(
    endpoint,
    decode: (json) => fromJson(json! as Map<String, dynamic>),
  );
{{#generate_update}}

  Future<{{model_class}}> update({{model_class}} item) => put(
    endpoint,
    body: toJson(item),
    decode: (json) => fromJson(json! as Map<String, dynamic>),
  );
{{/generate_update}}}
