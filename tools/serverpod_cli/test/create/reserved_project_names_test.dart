import 'dart:io';

import 'package:serverpod_cli/src/create/create.dart';
import 'package:serverpod_cli/src/create/template_context.dart';
import 'package:serverpod_cli/src/util/serverpod_cli_logger.dart';
import 'package:serverpod_logging_cli/serverpod_logging_cli.dart';
import 'package:serverpod_shared/log_io.dart' show LogLevel, TestLogWriter;
import 'package:test/test.dart';

void main() {
  late TestLogWriter writer;
  late Directory workingDirectory;

  setUp(() {
    writer = TestLogWriter();
    initializeLoggerWith(ServerpodCliLogger(writer));
    workingDirectory = Directory.systemTemp.createTempSync();
  });

  tearDown(() async {
    await closeLogger();
    workingDirectory.deleteSync(recursive: true);
  });

  Future<CreateResult> create(String name) => performCreate(
    name,
    false,
    dryRun: true,
    interactive: false,
    context: TemplateContext(),
    workingDirectory: workingDirectory,
  );

  test(
    'Given a reserved project name, '
    'when creating a project, '
    'then it fails without writing anything.',
    () async {
      final result = await create('test');
      await log.flush();

      expect(result, isA<CreateFailure>());
      expect(writer.entries.single.level, LogLevel.error);
      expect(
        writer.entries.single.message,
        'Invalid project name. "test" is reserved. '
        'The template depends on the test package.',
      );
      expect(workingDirectory.listSync(), isEmpty);
    },
  );

  test(
    'Given an unreserved project name, '
    'when creating a project, '
    'then it succeeds.',
    () async {
      expect(await create('my_project'), isA<CreateSuccess>());
    },
  );
}
