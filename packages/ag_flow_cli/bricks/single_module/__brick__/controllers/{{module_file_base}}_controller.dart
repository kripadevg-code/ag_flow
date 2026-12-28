import 'package:ag_flow/ag_flow.dart';
{{#has_model}}import 'package:{{app_package_name}}/{{{module_import_path}}}/models/{{model_file_base}}.dart';
{{/has_model}}import 'package:{{app_package_name}}/{{{module_import_path}}}/repos/{{module_file_base}}_repo.dart';

/// Loads this module's one record through the Repo; a write goes to the
/// same record and shows the result.
class {{module_class_prefix}}Controller extends AgBaseController<{{model_class}}>
    with AgRetrieve<{{model_class}}> {
  {{module_class_prefix}}Controller(this._repo);

  final {{module_class_prefix}}Repo _repo;

  @override
  Future<{{model_class}}> retrieve() => _repo.retrieve();
{{#generate_update}}
  Future<void> update({{model_class}} item) async {
    emit(AgPageState.success(await _repo.update(item)));
  }
{{/generate_update}}}
