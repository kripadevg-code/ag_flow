import 'dart:io';

import 'package:ag_flow_cli/src/generators/init_generator.dart';
import 'package:ag_flow_cli/src/io/executor.dart';
import 'package:ag_flow_cli/src/io/file_op.dart';
import 'package:ag_flow_cli/src/io/project.dart';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;

/// `ag init` — bootstraps the current project's `core/` skeleton so
/// `ag g m` has somewhere to wire generated modules into.
class InitCommand extends Command<int> {
  InitCommand({required this.logger}) {
    argParser.addFlag(
      'all',
      negatable: false,
      help:
          'In a project that is already set up, also create the missing tool files '
          '(CI, git hook, AGENTS.md, MCP configs).',
    );
  }

  final Logger logger;

  @override
  final name = 'init';

  @override
  final description = 'Bootstrap this project for AG: creates the lib/core/ skeleton.';

  @override
  Future<int> run() async {
    final projectRoot = Directory.current;
    if (!File(p.join(projectRoot.path, 'pubspec.yaml')).existsSync()) {
      logger.err(
        'No pubspec.yaml found in ${projectRoot.path} — is this a Dart/Flutter project?',
      );
      return ExitCode.usage.code;
    }

    final dryRun = globalResults?['dry-run'] as bool? ?? false;
    final generator = InitGenerator(
      project: Project(projectRoot),
      all: argResults?.flag('all') ?? false,
    );
    final leftOut = generator.leftOut;
    final ops = generator.plan();
    final written = await Executor(dryRun: dryRun, logger: logger).execute(ops);

    if (dryRun) {
      logger.info('\nDry run — no files were written.');
    } else if (written == 0) {
      logger.info('\nNothing to do — this project is already initialized.');
    } else if (ops.every((op) => op.kind != FileOpKind.create)) {
      logger.success('\nUpdated $written file(s).');
    } else {
      logger
        ..success('\nInitialized $written file(s).')
        ..info('\nNext steps:')
        ..info(
          '  1. In pubspec.yaml: ag_flow under dependencies, and '
          'ag_flow_cli under dev_dependencies (the architecture gate '
          'runs it via "dart run ag_flow_cli:ag").',
        )
        ..info(
          '  2. Set a real API base URL in lib/core/bindings/initial_binding.dart.',
        )
        ..info(
          '  3. Add go_router and material_ui — the app owns both versions:',
        )
        ..info('       flutter pub add go_router material_ui')
        ..info('  4. Wire the router in your main.dart:')
        ..info('       void main() {')
        ..info('         InitialBinding().dependencies();')
        ..info(
          '         runApp(MaterialApp.router(routerConfig: AppPages.router));',
        )
        ..info('       }')
        ..info('  5. Run "ag g m <module>" to generate your first module.')
        ..info(
          '  6. Enable the local architecture gate (optional, recommended):',
        )
        ..info('       git config core.hooksPath .githooks')
        ..info(
          "\nAGENTS.md now documents this project's architecture standard. "
          'Coding agents read it automatically, so they use "ag g m" and the '
          "framework's patterns instead of inventing their own. "
          '.github/workflows/ag.yaml runs "ag analyze" on every push, so '
          'code that breaks the architecture cannot merge.',
        )
        ..info(
          '\n.mcp.json, .cursor/mcp.json and .vscode/mcp.json register the '
          '"ag" MCP server for Claude Code, Cursor and VS Code, so an agent '
          'can call the generator directly (your editor may ask you to '
          'approve it first).',
        );
    }
    if (leftOut.isNotEmpty) {
      logger.info('\nLeft out: ${leftOut.join(', ')}.\nTo add them, run "ag init --all".');
    }
    return ExitCode.success.code;
  }
}
