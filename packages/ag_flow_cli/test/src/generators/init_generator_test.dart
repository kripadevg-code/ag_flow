import 'dart:convert';
import 'dart:io';

import 'package:ag_flow_cli/src/generators/init_generator.dart';
import 'package:ag_flow_cli/src/generators/mcp_config.dart';
import 'package:ag_flow_cli/src/io/executor.dart';
import 'package:ag_flow_cli/src/io/file_op.dart';
import 'package:ag_flow_cli/src/io/project.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

Directory _createBareApp() {
  final dir = Directory.systemTemp.createTempSync('ag_flow_cli_init_test_');
  File(
    p.join(dir.path, 'pubspec.yaml'),
  ).writeAsStringSync('name: sample_app\n');
  return dir;
}

void main() {
  final quietLogger = Logger(level: Level.quiet);
  late Directory appDir;

  setUp(() => appDir = _createBareApp());
  tearDown(() => appDir.deleteSync(recursive: true));

  group('InitGenerator', () {
    test('creates the full core/ skeleton on a bare project', () async {
      final ops = InitGenerator(project: Project(appDir)).plan();
      final written = await Executor(
        dryRun: false,
        logger: quietLogger,
      ).execute(ops);

      expect(written, 13);
      for (final relativePath in [
        'core/arguments/arguments.dart',
        'core/endpoints.dart',
        'core/routes/app_routes.dart',
        'core/routes/app_pages.dart',
        'core/routes/route_management.dart',
        'core/bindings/initial_binding.dart',
      ]) {
        expect(
          File(p.join(appDir.path, 'lib', relativePath)).existsSync(),
          isTrue,
          reason: relativePath,
        );
      }
    });

    test(
      'scaffolds the agent standard and the gate that enforces it',
      () async {
        final ops = InitGenerator(project: Project(appDir)).plan();
        await Executor(dryRun: false, logger: quietLogger).execute(ops);

        String rootFile(String relativePath) =>
            File(p.join(appDir.path, relativePath)).readAsStringSync();

        // The standard itself, at the project root where a coding agent
        // picks it up without being told.
        expect(
          rootFile('AGENTS.md'),
          allOf(
            contains('Page → Controller → Repo → Service → ApiProvider'),
            contains('ag g m'),
            contains('You MUST NOT'),
          ),
        );
        expect(
          rootFile('CLAUDE.md'),
          contains('AGENTS.md'),
          reason: 'CLAUDE.md points at the standard rather than duplicating it',
        );

        // Instructions are advisory; the gate is not.
        expect(
          rootFile(p.join('.github', 'workflows', 'ag.yaml')),
          contains('ag analyze'),
        );
        expect(
          rootFile(p.join('.githooks', 'pre-commit')),
          contains('ag analyze'),
        );
      },
    );

    test(
      'the pre-commit hook is written executable',
      () async {
        final ops = InitGenerator(project: Project(appDir)).plan();
        await Executor(dryRun: false, logger: quietLogger).execute(ops);

        final hook = File(p.join(appDir.path, '.githooks', 'pre-commit'));
        final mode = await Process.run('test', ['-x', hook.path]);
        expect(
          mode.exitCode,
          0,
          reason: 'git silently ignores a hook without the executable bit',
        );
      },
      skip: Platform.isWindows ? 'POSIX mode bits only' : null,
    );

    test(
      'the generated skeleton has a valid AppRoutes/_Routes/AppPages/RouteManagement shape',
      () async {
        final ops = InitGenerator(project: Project(appDir)).plan();
        await Executor(dryRun: false, logger: quietLogger).execute(ops);

        final appRoutes = File(
          p.join(appDir.path, 'lib', 'core', 'routes', 'app_routes.dart'),
        ).readAsStringSync();
        expect(appRoutes, contains('abstract class AppRoutes'));
        expect(appRoutes, contains('abstract class _Routes'));
        expect(appRoutes, contains("static const String initial = '/';"));

        final appPages = File(
          p.join(appDir.path, 'lib', 'core', 'routes', 'app_pages.dart'),
        ).readAsStringSync();
        expect(appPages, contains('abstract class AppPages'));
        expect(
          appPages,
          contains('static final List<RouteBase> pages = [];'),
        );
        // The app owns a plain GoRouter; AG owns no router of its own.
        expect(
          appPages,
          contains("import 'package:go_router/go_router.dart';"),
        );
        expect(appPages, contains('static final GoRouter router = GoRouter('));

        final routeManagement = File(
          p.join(appDir.path, 'lib', 'core', 'routes', 'route_management.dart'),
        ).readAsStringSync();
        expect(routeManagement, contains('abstract class RouteManagement'));

        final initialBinding = File(
          p.join(
            appDir.path,
            'lib',
            'core',
            'bindings',
            'initial_binding.dart',
          ),
        ).readAsStringSync();
        expect(
          initialBinding,
          contains('class InitialBinding extends AgBinding'),
        );
        expect(initialBinding, contains('put<ApiProvider>('));
      },
    );

    test(
      'running init twice never overwrites an already-initialized project',
      () async {
        final generator = InitGenerator(project: Project(appDir));
        await Executor(
          dryRun: false,
          logger: quietLogger,
        ).execute(generator.plan());

        final appRoutesPath = p.join(
          appDir.path,
          'lib',
          'core',
          'routes',
          'app_routes.dart',
        );
        File(appRoutesPath).writeAsStringSync(
          '// a developer already started customizing this file\n',
        );

        final secondOps = generator.plan();
        expect(
          secondOps,
          everyElement(
            isA<FileOp>().having(
              (op) => op.kind,
              'kind',
              FileOpKind.skipExisting,
            ),
          ),
        );
        final written = await Executor(
          dryRun: false,
          logger: quietLogger,
        ).execute(secondOps);

        expect(written, 0);
        expect(
          File(appRoutesPath).readAsStringSync(),
          '// a developer already started customizing this file\n',
        );
      },
    );

    test(
      'dry-run reports the planned files without writing anything',
      () async {
        final ops = InitGenerator(project: Project(appDir)).plan();
        final written = await Executor(
          dryRun: true,
          logger: quietLogger,
        ).execute(ops);

        expect(written, 0);
        expect(Directory(p.join(appDir.path, 'lib')).existsSync(), isFalse);
      },
    );
  });

  group('MCP client configs', () {
    Future<void> init() => Executor(
      dryRun: false,
      logger: quietLogger,
    ).execute(InitGenerator(project: Project(appDir)).plan());
    Map<String, Object?> read(String relativePath) =>
        jsonDecode(File(p.join(appDir.path, relativePath)).readAsStringSync())
            as Map<String, Object?>;
    const launch = {
      'command': 'dart',
      'args': ['run', 'ag_flow_cli:ag', 'mcp'],
    };

    test('registers the ag server for Claude Code, Cursor and VS Code', () async {
      await init();

      expect(read('.mcp.json'), {
        'mcpServers': {'ag': launch},
      });
      expect(read('.cursor/mcp.json'), {
        'mcpServers': {'ag': launch},
      });
      expect(read('.vscode/mcp.json'), {
        'servers': {
          'ag': {'type': 'stdio', ...launch, 'cwd': r'${workspaceFolder}'},
        },
      });
    });

    test('launches through fvm when the project, or a folder above it, pins its SDK', () async {
      File(p.join(appDir.path, '.fvmrc')).writeAsStringSync('{"flutter": "3.50.4"}');
      final nested = Directory(p.join(appDir.path, 'apps', 'mdm'))..createSync(recursive: true);

      for (final root in [appDir, nested]) {
        for (final config in mcpClientConfigs) {
          final json = jsonDecode(planMcpConfig(root, config).content) as Map<String, Object?>;
          final entry = (json[config.serversKey]! as Map<String, Object?>)['ag'];
          expect(entry, {
            ...config.entry,
            'command': 'fvm',
            'args': ['dart', 'run', 'ag_flow_cli:ag', 'mcp'],
          });
        }
      }
    });

    test('CI uses the Flutter version .fvmrc names, and stable without one', () {
      String workflow() => InitGenerator(
        project: Project(appDir),
      ).plan().singleWhere((o) => o.path.endsWith('ag.yaml')).content;
      final fvmrc = File(p.join(appDir.path, '.fvmrc'));
      const pin = 'channel: stable\n          flutter-version-file: .fvmrc\n';

      expect(workflow(), isNot(contains('flutter-version-file')));
      fvmrc.writeAsStringSync('{"flutter": "stable"}');
      expect(workflow(), isNot(contains('flutter-version-file')));
      fvmrc.writeAsStringSync('{"flutter": "3.50.4"}');
      expect(workflow(), contains(pin));
    });

    test('adds ag to an existing config and keeps every other key', () async {
      File(p.join(appDir.path, '.mcp.json')).writeAsStringSync(
        jsonEncode({
          'mcpServers': {
            'other': {'command': 'other'},
          },
          'extra': true,
        }),
      );

      final ops = InitGenerator(project: Project(appDir)).plan();
      final op = ops.singleWhere((o) => o.path.endsWith('${p.separator}.mcp.json'));
      expect(op.kind, FileOpKind.update);

      await init();
      expect(read('.mcp.json'), {
        'mcpServers': {
          'other': {'command': 'other'},
          'ag': launch,
        },
        'extra': true,
      });
    });

    test('a later run keeps deleted files deleted, and updates its own old entry', () async {
      await init();
      for (final deleted in ['.github', '.githooks', '.cursor', '.vscode']) {
        Directory(p.join(appDir.path, deleted)).deleteSync(recursive: true);
      }
      File(p.join(appDir.path, '.fvmrc')).writeAsStringSync('{"flutter": "3.50.4"}');

      final generator = InitGenerator(project: Project(appDir));
      expect(generator.leftOut, hasLength(4));
      await init();
      expect(Directory(p.join(appDir.path, '.github')).existsSync(), isFalse);
      expect(Directory(p.join(appDir.path, '.cursor')).existsSync(), isFalse);
      expect(read('.mcp.json'), {
        'mcpServers': {
          'ag': {
            'command': 'fvm',
            'args': ['dart', 'run', 'ag_flow_cli:ag', 'mcp'],
          },
        },
      });
      expect(generator.plan().where((op) => op.kind != FileOpKind.skipExisting), isEmpty);

      final all = InitGenerator(project: Project(appDir), all: true);
      expect(all.leftOut, isEmpty);
      expect(all.plan().where((op) => op.kind == FileOpKind.create), hasLength(4));
    });

    test('leaves a config alone when it already has ag or is not plain JSON', () {
      File(
        p.join(appDir.path, '.mcp.json'),
      ).writeAsStringSync('{"mcpServers": {"ag": {"command": "custom"}}}');
      File(p.join(appDir.path, '.vscode', 'mcp.json'))
        ..createSync(recursive: true)
        ..writeAsStringSync('// mine\n{"servers": {}}');

      FileOpKind kindFor(String relativePath) => planMcpConfig(
        appDir,
        mcpClientConfigs.singleWhere((c) => c.relativePath == relativePath),
      ).kind;

      expect(kindFor('.mcp.json'), FileOpKind.skipExisting);
      expect(kindFor(p.join('.vscode', 'mcp.json')), FileOpKind.skipExisting);
      expect(kindFor(p.join('.cursor', 'mcp.json')), FileOpKind.create);
    });
  });
}
