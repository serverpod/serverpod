import 'dart:collection';
import 'dart:io';

import 'package:serverpod_shared/src/environment_variables.dart';
import 'package:yaml/yaml.dart';

import 'config.dart';

const _userDefinedPasswordPrefix = 'SERVERPOD_PASSWORD_';

/// The map the passwords are collected in.
///
/// Windows reports the names of environment variables in upper case, so
/// `SERVERPOD_PASSWORD_database` arrives as `SERVERPOD_PASSWORD_DATABASE`. On
/// Windows the keys are therefore compared without case: a value lands under
/// the spelling it was first set with, and a lookup by the spelling the config
/// uses finds it, for built-in keys, config keys and custom keys alike. Every
/// other platform compares exactly, as before.
Map<String, String> _passwordMap() {
  if (!Platform.isWindows) return <String, String>{};

  return LinkedHashMap<String, String>(
    equals: (a, b) => a.toLowerCase() == b.toLowerCase(),
    hashCode: (key) => key.toLowerCase().hashCode,
  );
}

/// Keeps track of passwords used by the server. Passwords are loaded from
/// the config/passwords.yaml file.
class PasswordManager {
  /// The run mode the passwords are loaded from.
  String runMode;

  /// Creates a new [PasswordManager] for the specified runMode. Typically,
  /// this is automatically created by the [Serverpod].
  PasswordManager({
    required this.runMode,
  });

  /// Load all passwords for the current run mode from the supplied [Map].
  ///
  /// Passwords are be loaded in the following order:
  /// 1. Shared passwords from the config map
  /// 2. Run mode specific passwords from the config map
  /// 3. Serverpod password environment variables
  /// 4. Custom passwords from the SERVERPOD_PASSWORD_ prefix environment variable (e.g. SERVERPOD_PASSWORD_myApiKey=secret becomes a password with key 'myApiKey')
  ///
  /// Windows reports the names of environment variables in upper case, so the
  /// returned map compares keys without case there; see [_passwordMap].
  Map<String, String> loadPasswordsFromMap(
    Map passwordConfig, {
    Map<String, String> environment = const {},
  }) {
    var sharedPasswords = _extractPasswords(passwordConfig, 'shared');
    var runModePasswords = _extractPasswords(passwordConfig, runMode);

    var envPasswords = ServerpodPassword.values.fold<Map<String, String>>(
      {},
      (collection, password) {
        var envPassword = environment[password.envVariable];
        if (envPassword is! String) return collection;

        return {...collection, password.configKey: envPassword};
      },
    );

    envPasswords.addAll(_findUserDefinedPasswordsFromEnv(environment));

    return _passwordMap()
      ..addAll(sharedPasswords)
      ..addAll(runModePasswords)
      ..addAll(envPasswords);
  }

  /// Extracts the passwords from the variables with the
  /// [SERVERPOD_PASSWORD_] prefix.
  ///
  /// The key is the variable name without the prefix. Windows reports the
  /// names of environment variables in upper case, so the case the user wrote
  /// is lost there; the map [loadPasswordsFromMap] returns compares keys
  /// without case on Windows, which lets `SERVERPOD_PASSWORD_database` load
  /// the `database` password.
  Map<String, String> _findUserDefinedPasswordsFromEnv(
    Map<String, String> environment,
  ) {
    final userDefinedEnvPasswords = environment.entries
        .where(
          (entry) {
            if (!entry.key.startsWith(_userDefinedPasswordPrefix)) return false;
            return entry.key.length > _userDefinedPasswordPrefix.length;
          },
        )
        .map(
          (entry) => MapEntry(
            entry.key.substring(_userDefinedPasswordPrefix.length),
            entry.value,
          ),
        );

    return Map.fromEntries(userDefinedEnvPasswords);
  }

  Map<String, String> _extractPasswords(Map data, String key) {
    var extracted = data[key];
    if (extracted is! Map) return {};

    var invalidPasswordKeys = extracted.entries
        .where(
          (entry) => entry.key is! String || entry.value is! String,
        )
        .map((entry) => entry.key);

    if (invalidPasswordKeys.isNotEmpty) {
      throw StateError(
        'Invalid password entries in $key: ${invalidPasswordKeys.join(', ')}',
      );
    }

    return extracted.cast<String, String>();
  }

  /// Load all passwords for the current run mode.
  ///
  /// [serverDir] is the directory the `config/` folder lives under; when
  /// omitted the path is resolved relative to the current directory.
  Map<String, String> loadPasswords({String? serverDir}) {
    final passwordsFilePath = ServerpodConfig.passwordsConfigPath(
      serverDir: serverDir,
    );
    final file = File(passwordsFilePath);
    Map<String, Map> data = {};
    if (file.existsSync()) {
      final String contents;
      try {
        contents = file.readAsStringSync();
      } catch (e) {
        throw FormatException(
          'Failed to read passwords from "$passwordsFilePath": $e',
        );
      }
      final parsed = loadYaml(contents);
      if (parsed != null && parsed is! Map) {
        throw FormatException(
          'Expected a YAML map in "$passwordsFilePath", got ${parsed.runtimeType}.',
        );
      }
      if (parsed is Map) data = parsed.cast<String, Map>();
    }

    return loadPasswordsFromMap(data, environment: Platform.environment);
  }

  /// Merge custom passwords with the existing password collection.
  /// Custom passwords are loaded from the environment variables.
  /// Throws an [ArgumentError] if the custom password configuration contains reserved keywords
  Map<String, String> mergePasswords(
    List<({String envName, String alias})> config,
    Map<String, String> passwords, {
    Map<String, String> environment = const {},
  }) {
    var containsReservedPasswords = ServerpodPassword.values.any(
      (password) => config.any(
        (entry) =>
            (entry.envName == password.envVariable ||
            entry.alias == password.configKey),
      ),
    );

    if (containsReservedPasswords) {
      throw ArgumentError(
        'Custom password configuration contains Serverpod reserved passwords',
      );
    }

    final merged = _passwordMap()..addAll(passwords);

    for (final entry in config) {
      var envPassword = environment[entry.envName];
      if (envPassword is! String) continue;

      merged[entry.alias] = envPassword;
    }

    return merged;
  }
}
