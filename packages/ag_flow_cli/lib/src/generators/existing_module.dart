import 'dart:io';

import 'package:ag_flow_cli/src/generators/app_pages_updater.dart';
import 'package:ag_flow_cli/src/io/project.dart';
import 'package:ag_flow_cli/src/naming/module_path.dart';
import 'package:ag_flow_cli/src/naming/module_spec.dart';
import 'package:ag_flow_cli/src/naming/pluralizer.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;

/// The [ModuleSpec] for [modulePath], named the way [project] already names
/// it.
///
/// A root module's class prefix is a choice made once (the default plural,
/// `--plural`, or `--single`), so a later run and `ag analyze` must follow
/// what is there instead of deriving it again. The route's own binding is
/// the record: `binding: SupportBinding()` means the prefix is `Support`.
/// [pluralizer] names a root module that has no route yet.
ModuleSpec moduleSpecIn(
  Project project,
  ModulePath modulePath, {
  Pluralizer pluralizer = defaultPluralizer,
}) {
  final spec = ModuleSpec.from(modulePath, pluralizer: pluralizer);
  if (spec.isDetail) return spec;

  final appPages = File(p.join(project.libDir.path, 'core', 'routes', 'app_pages.dart'));
  if (!appPages.existsSync()) return spec;
  final unit = parseString(
    content: appPages.readAsStringSync(),
    throwIfDiagnostics: false,
  ).unit;

  const suffix = 'Binding';
  final binding = bindingClassFor(unit, spec.routeConstant);
  if (binding == null || !binding.endsWith(suffix) || binding == suffix) return spec;
  final prefix = binding.substring(0, binding.length - suffix.length);
  return ModuleSpec.from(modulePath, pluralizer: (_) => prefix);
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
