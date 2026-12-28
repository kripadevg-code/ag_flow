import 'dart:io';

import 'package:ag_flow_cli/src/generators/app_pages_updater.dart';
import 'package:ag_flow_cli/src/io/project.dart';
import 'package:ag_flow_cli/src/naming/module_path.dart';
import 'package:ag_flow_cli/src/naming/module_spec.dart';
import 'package:ag_flow_cli/src/naming/pluralizer.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

/// The [ModuleSpec] for [modulePath], named the way [project] already names
/// it.
///
/// A root module's class prefix is a choice made once (the default plural,
/// `--plural`, or `--single`), so a later run and `ag analyze` must follow
/// what is there instead of deriving it again. The route's own binding is
/// the record: `binding: SupportBinding()` means the prefix is `Support`.
/// [pluralizer] names a root module that has no route yet. A caller that
/// looks up many modules passes [appPages], so the file is parsed once.
ModuleSpec moduleSpecIn(
  Project project,
  ModulePath modulePath, {
  Pluralizer pluralizer = defaultPluralizer,
  CompilationUnit? appPages,
}) {
  final spec = ModuleSpec.from(modulePath, pluralizer: pluralizer);
  if (spec.isDetail) return spec;

  final unit = appPages ?? parseAppPages(project);
  if (unit == null) return spec;

  const suffix = 'Binding';
  final binding = bindingClassFor(unit, spec.routeConstant);
  if (binding == null || !binding.endsWith(suffix) || binding == suffix) return spec;
  final prefix = binding.substring(0, binding.length - suffix.length);
  return ModuleSpec.from(modulePath, pluralizer: (_) => prefix);
}

/// The parsed `core/routes/app_pages.dart`, or null when there is none.
CompilationUnit? parseAppPages(Project project) {
  final file = File(p.join(project.libDir.path, 'core', 'routes', 'app_pages.dart'));
  if (!file.existsSync()) return null;
  return parseString(content: file.readAsStringSync(), throwIfDiagnostics: false).unit;
}

/// Whether [spec] is a root module whose existing Controller loads one
/// record (`AgRetrieve`) instead of a list.
bool isSingleModule(Project project, ModuleSpec spec) {
  if (spec.isDetail) return false;
  final controller = File(
    p.join(
      project.moduleRootDir(spec.modulePath.rootSegment),
      'controllers',
      spec.controllerFile,
    ),
  );
  return controller.existsSync() && controller.readAsStringSync().contains('AgRetrieve<');
}
