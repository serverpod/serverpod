import 'dart:io';

import 'src/demo_auth.dart';
import 'src/generated/serverpod.dart';

/// The starting point of the Serverpod server. [configOverride] adjusts the
/// loaded configuration, as the demo's Cloud export does to pick its database.
Future<void> run(
  List<String> args, {
  ServerpodConfig Function(ServerpodConfig)? configOverride,
}) async {
  final pod = Serverpod(
    args,
    configOverride: configOverride,
    authenticationHandler: demoAuthenticationHandler,
  );

  // Serves a web build of the demo app placed here, as the Cloud export does.
  final app = Directory('web/app');
  if (app.existsSync()) pod.webServer.addRoute(FlutterRoute(app), '/');

  await pod.start();
}
