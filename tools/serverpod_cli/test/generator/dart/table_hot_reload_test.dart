import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as path;
import 'package:serverpod_cli/src/analyzer/models/definitions.dart';
import 'package:serverpod_cli/src/commands/start/kernel_compiler.dart';
import 'package:serverpod_cli/src/commands/start/server_process.dart';
import 'package:serverpod_cli/src/generator/dart/shared_code_generator.dart';
import 'package:serverpod_cli/src/runner/line_sink.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart' show InstanceRef;

import '../../test_util/builders/generator_config_builder.dart';
import '../../test_util/builders/model_class_definition_builder.dart';
import '../../test_util/builders/serializable_entity_field_definition_builder.dart';
import '../../test_util/file_system_entity_helpers.dart';

const _sharedPackageName = 'shared_pkg';

void main() {
  late Directory directory;
  late KernelCompiler compiler;
  late ServerProcess serverProcess;
  late String isolateId;
  late String libraryId;
  final output = <String>[];

  setUpAll(() {
    initializeLogger();
  });

  tearDownAll(() async {
    await closeLogger();
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('table_hot_reload_');
    output.clear();
    final packages = await Isolate.packageConfig;
    compiler = KernelCompiler(
      entryPoint: '${directory.path}/main.dart',
      outputDill: '${directory.path}/.dart_tool/serverpod/server.dill',
      packagesPath: packages!.toFilePath(),
    );
    serverProcess = ServerProcess(
      serverDir: directory.path,
      serverArgs: [],
      dartExecutable: compiler.dartExecutable,
      enableVmService: true,
      vmServiceInfoFile: '${directory.path}/.dart_tool/serverpod/service.json',
      stdoutSink: LineSink(output.add),
      stderrSink: LineSink(output.add),
    );
  });

  tearDown(() async {
    await serverProcess.stop();
    await compiler.dispose();
    await directory.deleteWithRetry(recursive: true);
  });

  Future<String> compile() async {
    final changedPaths = await directory
        .list(recursive: true)
        .where((entry) => entry is File && entry.path.endsWith('.dart'))
        .map((entry) => entry.path)
        .toSet();
    final result = await compiler.compile(changedPaths: changedPaths);
    if (result.errorCount > 0) {
      throw StateError(result.compilerOutputLines.join('\n'));
    }
    await compiler.accept();

    return result.dillOutput!;
  }

  Future<void> start() async {
    await File('${directory.path}/main.dart').writeAsString(_main);
    await compiler.start();
    await serverProcess.start(dillPath: await compile());
    await serverProcess.connectToVmService();

    final service = serverProcess.vmService;
    if (service == null) {
      throw StateError('VM service did not connect:\n${output.join('\n')}');
    }
    final vm = await service.getVM();
    isolateId = vm.isolates!.singleWhere((item) => item.name == 'main').id!;
    final mainIsolate = await service.getIsolate(isolateId);
    libraryId = mainIsolate.rootLib!.id!;
  }

  Future<void> reload() async {
    final reloaded = await serverProcess.reload(await compile());
    if (!reloaded) {
      throw StateError('Hot reload failed:\n${output.join('\n')}');
    }
  }

  Future<Object?> readColumns() async {
    final result = await serverProcess.vmService!.evaluate(
      isolateId,
      libraryId,
      'jsonEncode(columnNames())',
    );
    if (result is! InstanceRef || result.valueAsString == null) {
      throw StateError('Column evaluation failed: ${result.json}');
    }

    return jsonDecode(result.valueAsString!);
  }

  group('Given a running server that has used a table,', () {
    late Object? before;

    setUp(() async {
      await _writeModel(directory, fields: ['name']);
      await start();
      before = await readColumns();
    });

    group('when a field is added to the model and the server hot reloads,', () {
      late Object? after;

      setUp(() async {
        await _writeModel(directory, fields: ['name', 'nickname']);
        await reload();
        after = await readColumns();
      });

      test('then the table has the new column.', () {
        expect(before, ['id', 'name']);
        expect(after, ['id', 'name', 'nickname']);
      });
    });
  });
}

/// Writes the model library as `serverpod generate` would for a table model
/// with the given String [fields]. The shared generator is used because its
/// output depends only on packages that this package depends on.
Future<void> _writeModel(
  Directory directory, {
  required List<String> fields,
}) async {
  var model = ModelClassDefinitionBuilder()
      .withClassName('Example')
      .withFileName('example')
      .withTableName('example')
      .withDatabase(ModelDatabaseDefinition.all)
      .withSharedPackageName(_sharedPackageName)
      .withFields([
        for (var field in fields)
          FieldDefinitionBuilder()
              .withName(field)
              .withTypeDefinition('String', false)
              .withScope(ModelFieldScopeDefinition.all)
              .withShouldPersist(true)
              .build(),
      ])
      .build();

  var codeMap = const DartSharedCodeGenerator().generateSerializableModelsCode(
    models: [model],
    config: GeneratorConfigBuilder()
        .withServerPackageDirectoryPathParts(['server'])
        .withSharedModelsSourcePathsParts({
          _sharedPackageName: ['shared'],
        })
        .withModules([])
        .build(),
  );

  await File(
    path.join(directory.path, 'example.dart'),
  ).writeAsString(codeMap.values.single);
}

const _main = '''
import 'dart:convert';
import 'dart:io';

import 'example.dart';

Object columnNames() {
  try {
    return Example.t.columns.map((column) => column.columnName).toList();
  } on Error catch (error) {
    return error.toString();
  }
}

void main() {
  ProcessSignal.sigint.watch().listen((_) => exit(0));
  Future<void>.delayed(const Duration(hours: 1));
}
''';
