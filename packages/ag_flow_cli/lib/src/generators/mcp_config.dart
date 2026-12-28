import 'dart:convert';
import 'dart:io';

import 'package:ag_flow_cli/src/io/file_op.dart';
import 'package:path/path.dart' as p;

/// The name every client config registers the AG server under.
const mcpServerName = 'ag';

/// How a client launches `ag mcp`: through the project's own
/// `ag_flow_cli` dev_dependency, so the server always matches the version
/// the project pins. `dart run` walks up from its working directory to the
/// nearest `pubspec.yaml`, so any folder inside the project works, and it
/// prints nothing on stdout before the server starts — stdout is the MCP
/// channel.
const Map<String, Object> _launch = {
  'command': 'dart',
  'args': ['run', 'ag_flow_cli:ag', 'mcp'],
};

/// The same launch for a project that pins its SDK with FVM: the `dart` on
/// PATH may be another version, which `dart run` refuses to resolve with.
const Map<String, Object> _fvmLaunch = {
  'command': 'fvm',
  'args': ['dart', 'run', 'ag_flow_cli:ag', 'mcp'],
};

/// Whether [root] pins its SDK with FVM — in its own `.fvmrc`, or in a
/// parent folder's (a monorepo), which is where `fvm` itself looks.
bool usesFvm(Directory root) {
  for (var dir = root.absolute; ; dir = dir.parent) {
    if (File(p.join(dir.path, '.fvmrc')).existsSync()) return true;
    if (dir.path == dir.parent.path) return false;
  }
}

/// One coding agent's project-level MCP config file.
class McpClientConfig {
  const McpClientConfig(this.relativePath, this.serversKey, this.entry);

  /// Where the client reads its project config, relative to the root.
  final String relativePath;

  /// The top-level key the client lists its servers under.
  final String serversKey;

  /// The `ag` server entry in this client's format, for `dart` on PATH.
  final Map<String, Object> entry;
}

/// Claude Code (`.mcp.json`), Cursor (`.cursor/mcp.json`) and VS Code
/// (`.vscode/mcp.json`), each in the format its own docs define.
final mcpClientConfigs = [
  const McpClientConfig('.mcp.json', 'mcpServers', _launch),
  McpClientConfig(p.join('.cursor', 'mcp.json'), 'mcpServers', _launch),
  McpClientConfig(p.join('.vscode', 'mcp.json'), 'servers', {
    'type': 'stdio',
    ..._launch,
    'cwd': r'${workspaceFolder}',
  }),
];

/// Plans the `ag` entry in one client's config under [root].
///
/// A missing file is created. In an existing one only the `ag` entry ever
/// changes — every other server and key is kept. An entry an earlier
/// `ag init` wrote is brought up to date; one the developer changed is left
/// alone, as is a file that is not plain JSON (VS Code allows comments,
/// which re-encoding would drop).
FileOp planMcpConfig(Directory root, McpClientConfig config) {
  final entry = {...config.entry, if (usesFvm(root)) ..._fvmLaunch};
  final path = p.join(root.path, config.relativePath);
  final file = File(path);
  if (!file.existsSync()) {
    return FileOp.create(
      path: path,
      content: _encode({
        config.serversKey: {mcpServerName: entry},
      }),
    );
  }

  final Object? decoded;
  try {
    decoded = jsonDecode(file.readAsStringSync());
  } on FormatException {
    return FileOp.skipExisting(path: path);
  }
  if (decoded is! Map<String, Object?>) return FileOp.skipExisting(path: path);

  final servers = decoded[config.serversKey] ?? <String, Object?>{};
  if (servers is! Map<String, Object?>) return FileOp.skipExisting(path: path);
  if (servers[mcpServerName] case final current?) {
    bool isCurrent(Object other) => _encode(current) == _encode(other);
    final writtenByInit = isCurrent(config.entry) || isCurrent({...config.entry, ..._fvmLaunch});
    if (!writtenByInit || isCurrent(entry)) return FileOp.skipExisting(path: path);
  }
  return FileOp.update(
    path: path,
    content: _encode({
      ...decoded,
      config.serversKey: {...servers, mcpServerName: entry},
    }),
  );
}

String _encode(Object json) => '${const JsonEncoder.withIndent('  ').convert(json)}\n';
