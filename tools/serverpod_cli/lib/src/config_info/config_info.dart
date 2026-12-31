import 'package:serverpod_service_client/serverpod_service_client.dart';
import 'package:serverpod_shared/serverpod_shared.dart';

class ConfigInfo {
  String? serverId;
  late ServerpodConfig config;

  ConfigInfo(String runMode, {required String serverDir, this.serverId}) {
    var passwords = PasswordManager(runMode: runMode).loadPasswords(
      serverDir: serverDir,
    );
    config = ServerpodConfig.load(
      runMode,
      serverId,
      passwords,
      serverDir: serverDir,
    );
  }

  /// The insights server address the config file names, or throws
  /// [InsightsServerUnavailableException] naming [command] when it names none.
  ///
  /// A running pod can listen elsewhere, so prefer the address it reported.
  String configuredInsightsAddress({required String command}) {
    var insightsServer = config.insightsServer;
    if (insightsServer == null) {
      throw InsightsServerUnavailableException(
        command,
        runMode: config.runMode,
      );
    }

    return '${insightsServer.publicScheme}://'
        '${insightsServer.publicHost}:${insightsServer.publicPort}/';
  }

  /// Service client for the insights server at [address].
  Client createServiceClientFor(String address) =>
      Client(address)..authKeyProvider = ServiceAuthKeyProvider('CLI', config);
}

/// Thrown by a command that needs the Insights server when the server runs
/// without one.
///
/// The server runs without it when its config has no `insightsServer` section,
/// or when its `serviceSecret` is too short and the server disables it.
class InsightsServerUnavailableException implements Exception {
  const InsightsServerUnavailableException(
    this.command, {
    required this.runMode,
    this.hint,
  });

  final String command;

  /// The run mode whose config file the message names.
  final String runMode;

  /// A way to reach the same end without the Insights server.
  final String? hint;

  @override
  String toString() {
    final message =
        'The server runs without the Insights server, so $command is not '
        'available. The Insights server needs an `insightsServer` section in '
        '`config/$runMode.yaml` and a `serviceSecret` longer than 20 '
        'characters in `config/passwords.yaml`. Restart the server once both '
        'are in place.';
    return hint == null ? message : '$message $hint';
  }
}
