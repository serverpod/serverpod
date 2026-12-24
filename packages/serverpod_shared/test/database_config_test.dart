import 'package:path/path.dart' as p;
import 'package:serverpod_shared/serverpod_shared.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  var runMode = 'development';
  // Setting the serverId to null as the default value.
  // ignore: avoid_init_to_null
  var serverId = null;
  var passwords = {'serviceSecret': 'longpasswordthatisrequired'};

  test(
    'Given a Serverpod config with api server configuration when loading from Map then database configuration is null.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
''';

      const runMode = 'myRunMode';
      const serverId = 'myServerId';
      const passwords = {'serviceSecret': 'LONG_PASSWORD_THAT_IS_REQUIRED'};

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        passwords,
        loadYaml(serverpodConfig),
      );

      expect(config.database, isNull);
    },
  );

  test(
    'Given a Serverpod config with database configuration without password when loading from Map then exception is thrown.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
''';

      expect(
        () => ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          passwords,
          loadYaml(serverpodConfig),
        ),
        throwsA(
          isA<PasswordMissingException>()
              .having(
                (e) => e.passwordName,
                'passwordName',
                equals('database'),
              )
              .having(
                (e) => e.envVarName,
                'envVarName',
                equals('SERVERPOD_PASSWORD_database'),
              ),
        ),
      );
    },
  );

  test(
    'Given a Serverpod config with database configuration missing required field when loading from Map then exception is thrown.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  name: testDb
  user: test
''';

      expect(
        () => ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          {...passwords, 'database': 'password'},
          loadYaml(serverpodConfig),
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            equals(
              'Exception: database is missing required configuration for port.',
            ),
          ),
        ),
      );
    },
  );

  test(
    'Given a Serverpod config with database configuration when loading from Map then database configuration is set.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(config.database?.host, 'localhost');
      expect(config.database?.port, 5432);
      expect(config.database?.name, 'testDb');
      expect(config.database?.user, 'test');
      expect(config.database?.password, 'password');
      expect(config.database?.requireSsl, isFalse);
      expect(config.database?.isUnixSocket, isFalse);
      expect(config.database?.searchPaths, isNull);
      expect(config.database?.dialect, DatabaseDialect.postgres);
    },
  );

  test(
    'Given a Serverpod config with only the api server configuration but the environment variables containing the config for the database when loading from Map then the database config is created.',
    () {
      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        {
          'apiServer': {
            'port': 8080,
            'publicHost': 'localhost',
            'publicPort': 8080,
            'publicScheme': 'http',
          },
        },
        environment: {
          'SERVERPOD_DATABASE_HOST': 'localhost',
          'SERVERPOD_DATABASE_PORT': '5432',
          'SERVERPOD_DATABASE_NAME': 'serverpod',
          'SERVERPOD_DATABASE_USER': 'admin',
        },
      );

      expect(config.database?.host, 'localhost');
      expect(config.database?.port, 5432);
      expect(config.database?.name, 'serverpod');
      expect(config.database?.user, 'admin');
      expect(config.database?.dialect, DatabaseDialect.postgres);
    },
  );

  test(
    'Given a Serverpod config map with half the values and the environment variables the other half for the database when loading from Map then configuration then the database config is created',
    () {
      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        {
          'apiServer': {
            'port': 8080,
            'publicHost': 'localhost',
            'publicPort': 8080,
            'publicScheme': 'http',
          },
          'database': {
            'port': 5432,
            'name': 'serverpod',
          },
        },
        environment: {
          'SERVERPOD_DATABASE_HOST': 'localhost',
          'SERVERPOD_DATABASE_USER': 'admin',
        },
      );

      expect(config.database?.host, 'localhost');
      expect(config.database?.port, 5432);
      expect(config.database?.name, 'serverpod');
      expect(config.database?.user, 'admin');
    },
  );

  test(
    'Given a Serverpod config map with all the values and the environment variables for the database when loading from Map then the config is overridden by the environment variables.',
    () {
      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        {
          'apiServer': {
            'port': 8080,
            'publicHost': 'localhost',
            'publicPort': 8080,
            'publicScheme': 'http',
          },
          'database': {
            'host': 'localhost',
            'port': 5432,
            'name': 'serverpod',
            'user': 'admin',
          },
        },
        environment: {
          'SERVERPOD_DATABASE_HOST': 'remotehost',
          'SERVERPOD_DATABASE_PORT': '5433',
          'SERVERPOD_DATABASE_NAME': 'remote_serverpod',
          'SERVERPOD_DATABASE_USER': 'remote_admin',
        },
      );

      expect(config.database?.host, 'remotehost');
      expect(config.database?.port, 5433);
      expect(config.database?.name, 'remote_serverpod');
      expect(config.database?.user, 'remote_admin');
    },
  );

  test(
    'Given a Serverpod config with only the api server configuration but the environment variables containing the optional database variable require ssl then the database config takes the value from the env.',
    () {
      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        {
          'apiServer': {
            'port': 8080,
            'publicHost': 'localhost',
            'publicPort': 8080,
            'publicScheme': 'http',
          },
        },
        environment: {
          'SERVERPOD_DATABASE_HOST': 'localhost',
          'SERVERPOD_DATABASE_PORT': '5432',
          'SERVERPOD_DATABASE_NAME': 'serverpod',
          'SERVERPOD_DATABASE_USER': 'admin',
          'SERVERPOD_DATABASE_REQUIRE_SSL': 'true',
        },
      );

      expect(config.database?.requireSsl, true);
    },
  );

  test(
    'Given a Serverpod config with only the api server configuration but the environment variables containing the optional database variable isUnixSocket then the database config takes the value from the env.',
    () {
      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        {
          'apiServer': {
            'port': 8080,
            'publicHost': 'localhost',
            'publicPort': 8080,
            'publicScheme': 'http',
          },
        },
        environment: {
          'SERVERPOD_DATABASE_HOST': 'localhost',
          'SERVERPOD_DATABASE_PORT': '5432',
          'SERVERPOD_DATABASE_NAME': 'serverpod',
          'SERVERPOD_DATABASE_USER': 'admin',
          'SERVERPOD_DATABASE_IS_UNIX_SOCKET': 'true',
        },
      );

      expect(config.database?.isUnixSocket, true);
    },
  );

  test(
    'Given a Serverpod config with only the api server configuration but the environment variables containing the optional database variable searchPaths then the database config takes the value from the env.',
    () {
      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        {
          'apiServer': {
            'port': 8080,
            'publicHost': 'localhost',
            'publicPort': 8080,
            'publicScheme': 'http',
          },
        },
        environment: {
          'SERVERPOD_DATABASE_HOST': 'localhost',
          'SERVERPOD_DATABASE_PORT': '5432',
          'SERVERPOD_DATABASE_NAME': 'serverpod',
          'SERVERPOD_DATABASE_USER': 'admin',
          'SERVERPOD_DATABASE_SEARCH_PATHS': 'custom_path',
        },
      );

      expect(config.database?.searchPaths, isA<List<String>?>());
      expect(config.database?.searchPaths, equals(['custom_path']));
    },
  );

  test(
    'Given a Serverpod config with database configuration including searchPaths when loading from Map then the database config is set correctly.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  searchPaths: custom_path
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(config.database?.searchPaths, equals(['custom_path']));
    },
  );

  test(
    'Given a Serverpod config with both config file and environment variables for searchPaths when loading from Map then the environment variable overrides the config file.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  searchPaths: config_file_path
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
        environment: {
          'SERVERPOD_DATABASE_SEARCH_PATHS': 'env_path',
        },
      );

      expect(config.database?.searchPaths, equals(['env_path']));
    },
  );

  test(
    'Given a Serverpod config with a list of searchPaths when loading from Map then all search paths are parsed.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  searchPaths: first_search_path, second_search_path, third_search_path
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(
        config.database?.searchPaths,
        equals([
          'first_search_path',
          'second_search_path',
          'third_search_path',
        ]),
      );
    },
  );

  test(
    'Given a SERVERPOD_DATABASE_SEARCH_PATHS with a list of searchPaths when loading from Map then all search paths are parsed.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
        environment: {
          'SERVERPOD_DATABASE_SEARCH_PATHS':
              'first_search_path, second_search_path, third_search_path',
        },
      );

      expect(
        config.database?.searchPaths,
        equals([
          'first_search_path',
          'second_search_path',
          'third_search_path',
        ]),
      );
    },
  );

  test(
    'Given a Serverpod config with database configuration when loading from Map then maxConnectionCount uses default value.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(
        config.database?.maxConnectionCount,
        DatabaseConfig.defaultMaxConnectionCount,
      );
    },
  );

  test(
    'Given a Serverpod config with database configuration including maxConnectionCount when loading from Map then maxConnectionCount is set correctly.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  maxConnectionCount: 20
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(config.database?.maxConnectionCount, 20);
    },
  );

  test(
    'Given a Serverpod config with only the api server configuration but the environment variables containing the optional database variable maxConnectionCount then the database config takes the value from the env.',
    () {
      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        {
          'apiServer': {
            'port': 8080,
            'publicHost': 'localhost',
            'publicPort': 8080,
            'publicScheme': 'http',
          },
        },
        environment: {
          'SERVERPOD_DATABASE_HOST': 'localhost',
          'SERVERPOD_DATABASE_PORT': '5432',
          'SERVERPOD_DATABASE_NAME': 'serverpod',
          'SERVERPOD_DATABASE_USER': 'admin',
          'SERVERPOD_DATABASE_MAX_CONNECTION_COUNT': '30',
        },
      );

      expect(config.database?.maxConnectionCount, 30);
    },
  );

  test(
    'Given a Serverpod config with both config file and environment variables for maxConnectionCount when loading from Map then the environment variable overrides the config file.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  maxConnectionCount: 20
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
        environment: {
          'SERVERPOD_DATABASE_MAX_CONNECTION_COUNT': '50',
        },
      );

      expect(config.database?.maxConnectionCount, 50);
    },
  );

  test(
    'Given a Serverpod config with database configuration including negative maxConnectionCount when loading from Map then maxConnectionCount is set to null.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  maxConnectionCount: -1
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(config.database?.maxConnectionCount, isNull);
    },
  );

  test(
    'Given a Serverpod config with database configuration including zero maxConnectionCount when loading from Map then maxConnectionCount is set to null.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  maxConnectionCount: 0
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(config.database?.maxConnectionCount, isNull);
    },
  );

  test(
    'Given a DatabaseConfig created with null maxConnectionCount then maxConnectionCount is null.',
    () {
      var config = DatabaseConfig(
        host: 'localhost',
        port: 5432,
        name: 'testDb',
        user: 'test',
        password: 'password',
        maxConnectionCount: null,
      );

      expect(config.maxConnectionCount, isNull);
    },
  );

  test(
    'Given a Serverpod config with database dialect postgres when loading from Map then PostgresDatabaseConfig is set.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: postgres
  host: localhost
  port: 5432
  name: testDb
  user: test
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      expect(config.database, isA<PostgresDatabaseConfig>());
      expect(config.database!.dialect, DatabaseDialect.postgres);
    },
  );

  group(
    'Given a Serverpod config with database dialect sqlite and filePath when loading from Map',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
  filePath: /tmp/serverpod.sqlite
''';

      late var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        passwords,
        loadYaml(serverpodConfig),
      );

      test('then SqliteDatabaseConfig is set.', () {
        expect(config.database, isA<SqliteDatabaseConfig>());
        expect(config.database!.dialect, DatabaseDialect.sqlite);
      });

      late final sqliteConfig = config.database! as SqliteDatabaseConfig;

      test('then SqliteDatabaseConfig filePath is set correctly.', () {
        expect(sqliteConfig.filePath, '/tmp/serverpod.sqlite');
      });

      test('then SqliteDatabaseConfig maxConnectionCount uses default.', () {
        expect(
          sqliteConfig.maxConnectionCount,
          DatabaseConfig.defaultMaxConnectionCount,
        );
      });
    },
  );

  test(
    'Given a Serverpod config with database dialect sqlite and filePath including maxConnectionCount when loading from Map then SqliteDatabaseConfig maxConnectionCount is set correctly.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
  filePath: /tmp/serverpod.sqlite
  maxConnectionCount: 20
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        passwords,
        loadYaml(serverpodConfig),
      );

      expect(config.database, isA<SqliteDatabaseConfig>());
      final sqliteConfig = config.database! as SqliteDatabaseConfig;
      expect(sqliteConfig.maxConnectionCount, 20);
    },
  );

  test(
    'Given a Serverpod config with database dialect sqlite and filePath including zero maxConnectionCount when loading from Map then SqliteDatabaseConfig maxConnectionCount is null.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
  filePath: /tmp/serverpod.sqlite
  maxConnectionCount: 0
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        passwords,
        loadYaml(serverpodConfig),
      );

      expect(config.database, isA<SqliteDatabaseConfig>());
      final sqliteConfig = config.database! as SqliteDatabaseConfig;
      expect(sqliteConfig.maxConnectionCount, isNull);
    },
  );

  test(
    'Given a Serverpod config with database dialect sqlite and filePath including negative maxConnectionCount when loading from Map then SqliteDatabaseConfig maxConnectionCount is null.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
  filePath: /tmp/serverpod.sqlite
  maxConnectionCount: -1
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        passwords,
        loadYaml(serverpodConfig),
      );

      expect(config.database, isA<SqliteDatabaseConfig>());
      final sqliteConfig = config.database! as SqliteDatabaseConfig;
      expect(sqliteConfig.maxConnectionCount, isNull);
    },
  );

  test(
    'Given a Serverpod config with database dialect sqlite but missing filePath when loading from Map then ArgumentError is thrown.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
''';

      expect(
        () => ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          passwords,
          loadYaml(serverpodConfig),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Invalid SQLite database configuration'),
          ),
        ),
      );
    },
  );

  test(
    'Given a Serverpod config with database dialect sqlite but empty filePath when loading from Map then ArgumentError is thrown.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
  filePath: ''
''';

      expect(
        () => ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          passwords,
          loadYaml(serverpodConfig),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Invalid SQLite database configuration'),
          ),
        ),
      );
    },
  );

  test(
    'Given a Serverpod config with database filePath but no dialect when loading from Map then SqliteDatabaseConfig is used via fallback.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  filePath: /var/lib/app.db
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        passwords,
        loadYaml(serverpodConfig),
      );

      expect(config.database, isA<SqliteDatabaseConfig>());
      final sqliteConfig = config.database! as SqliteDatabaseConfig;
      expect(sqliteConfig.filePath, '/var/lib/app.db');
    },
  );

  group('Given a Serverpod config without a database section', () {
    ServerpodConfig loadWith(Map<String, String> environment) =>
        ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          passwords,
          {
            'apiServer': {
              'port': 8080,
              'publicHost': 'localhost',
              'publicPort': 8080,
              'publicScheme': 'http',
            },
          },
          environment: environment,
        );

    test(
      'when the environment sets the SQLite file path, '
      'then the database config is a SQLite config with that path.',
      () {
        final config = loadWith({
          'SERVERPOD_DATABASE_FILE_PATH': '/var/lib/app.db',
        });

        expect(
          config.database,
          isA<SqliteDatabaseConfig>().having(
            (c) => c.filePath,
            'filePath',
            '/var/lib/app.db',
          ),
        );
      },
    );

    test(
      'when the environment sets the dialect to sqlite and a file path, '
      'then the database config is a SQLite config with that path.',
      () {
        final config = loadWith({
          'SERVERPOD_DATABASE_DIALECT': 'sqlite',
          'SERVERPOD_DATABASE_FILE_PATH': '/var/lib/app.db',
        });

        expect(
          config.database,
          isA<SqliteDatabaseConfig>().having(
            (c) => c.filePath,
            'filePath',
            '/var/lib/app.db',
          ),
        );
      },
    );

    test(
      'when the environment sets the dialect to sqlite without a file path, '
      'then an ArgumentError is thrown.',
      () {
        expect(
          () => loadWith({'SERVERPOD_DATABASE_DIALECT': 'sqlite'}),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('Invalid SQLite database configuration'),
            ),
          ),
        );
      },
    );
  });

  test(
    'Given a Serverpod config with a SQLite database, '
    'when the environment sets the file path, '
    'then the environment variable overrides the config file.',
    () {
      final config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        passwords,
        loadYaml('''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
  filePath: /tmp/serverpod.sqlite
'''),
        environment: {'SERVERPOD_DATABASE_FILE_PATH': '/var/lib/app.db'},
      );

      expect(
        config.database,
        isA<SqliteDatabaseConfig>().having(
          (c) => c.filePath,
          'filePath',
          '/var/lib/app.db',
        ),
      );
    },
  );

  test(
    'Given a Serverpod config with a Postgres database, '
    'when the environment sets the dialect to sqlite and a file path, '
    'then the database config is a SQLite config with that path.',
    () {
      final config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml('''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
'''),
        environment: {
          'SERVERPOD_DATABASE_DIALECT': 'sqlite',
          'SERVERPOD_DATABASE_FILE_PATH': '/var/lib/app.db',
        },
      );

      expect(
        config.database,
        isA<SqliteDatabaseConfig>().having(
          (c) => c.filePath,
          'filePath',
          '/var/lib/app.db',
        ),
      );
    },
  );

  test(
    'Given a SqliteDatabaseConfig created directly then filePath and dialect are correct.',
    () {
      var config = SqliteDatabaseConfig(filePath: '/path/to/db.sqlite');

      expect(config.filePath, '/path/to/db.sqlite');
      expect(config.dialect, DatabaseDialect.sqlite);
    },
  );

  test(
    'Given a SqliteDatabaseConfig with a relative filePath, '
    'when resolving local path against a base directory, '
    'then the local path is resolved correctly.',
    () {
      final config = SqliteDatabaseConfig(filePath: 'data/app.db');

      expect(
        config.withResolvedLocalPath('/srv/server').filePath,
        p.normalize(p.join('/srv/server', 'data', 'app.db')),
      );
    },
  );

  test(
    'Given a SqliteDatabaseConfig with an absolute filePath, '
    'when resolving local path against a base directory, '
    'then the config is returned unchanged.',
    () {
      final config = SqliteDatabaseConfig(filePath: '/var/lib/app.db');

      expect(
        identical(config.withResolvedLocalPath('/srv/server'), config),
        isTrue,
      );
    },
  );

  test(
    'Given a SqliteDatabaseConfig with a :memory: filePath, '
    'when resolving local path against a base directory, '
    'then the config is returned unchanged.',
    () {
      final config = SqliteDatabaseConfig(filePath: ':memory:');

      expect(
        identical(config.withResolvedLocalPath('/srv/server'), config),
        isTrue,
      );
    },
  );

  test(
    'Given a PostgresDatabaseConfig with a relative dataPath, '
    'when resolving local path against a base directory, '
    'then the local path is resolved correctly.',
    () {
      final config = PostgresDatabaseConfig.embedded(
        dataPath: '.serverpod/pgdata',
        name: 'app',
      );

      expect(
        config.withResolvedLocalPath('/srv/server').dataPath,
        p.normalize(p.join('/srv/server', '.serverpod', 'pgdata')),
      );
    },
  );

  test(
    'Given a PostgresDatabaseConfig with an absolute dataPath, '
    'when resolving local path against a base directory, '
    'then the config is returned unchanged.',
    () {
      final config = PostgresDatabaseConfig.embedded(
        dataPath: '/var/lib/pgdata',
        name: 'app',
      );

      expect(
        identical(config.withResolvedLocalPath('/srv/server'), config),
        isTrue,
      );
    },
  );

  test(
    'Given a PostgresDatabaseConfig with a null dataPath, '
    'when resolving local path against a base directory, '
    'then the config is returned unchanged.',
    () {
      final config = PostgresDatabaseConfig(
        host: 'localhost',
        port: 5432,
        user: 'postgres',
        password: 'secret',
        name: 'app',
      );

      expect(
        identical(config.withResolvedLocalPath('/srv/server'), config),
        isTrue,
      );
    },
  );

  test(
    'Given a SqliteDatabaseConfig with custom maxConnectionCount then value is set.',
    () {
      var config = SqliteDatabaseConfig(
        filePath: '/db.sqlite',
        maxConnectionCount: 3,
      );

      expect(config.maxConnectionCount, 3);
    },
  );

  test(
    'Given a SqliteDatabaseConfig when calling toString then output contains filePath and dialect.',
    () {
      var config = SqliteDatabaseConfig(filePath: '/tmp/db.sqlite');
      var str = config.toString();

      expect(
        str,
        '''
database file path: /tmp/db.sqlite
database max connection count: ${DatabaseConfig.defaultMaxConnectionCount}
database dialect: sqlite
''',
      );
    },
  );

  test(
    'Given a database config with both Postgres and SQLite options when loading from Map then Postgres is used by default.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  filePath: /tmp/serverpod.sqlite
  host: localhost
  port: 5432
  name: testDb
  user: test
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );
      expect(config.database, isA<PostgresDatabaseConfig>());
      expect(config.database!.dialect, DatabaseDialect.postgres);
    },
  );

  test(
    'Given a Serverpod config with database dialect invalid when loading from Map then ArgumentError is thrown.',
    () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: invalid
''';

      expect(
        () => ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          passwords,
          loadYaml(serverpodConfig),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'No enum value with that name',
          ),
        ),
      );
    },
  );

  group('Given a Postgres database config', () {
    test('when dataPath is omitted then it is null.', () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      final db = config.database!;
      expect(db, isA<PostgresDatabaseConfig>());
      expect((db as PostgresDatabaseConfig).dataPath, isNull);
    });

    test('when dataPath is set then it is normalized on the config.', () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  dataPath: .serverpod/pgdata
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      final db = config.database! as PostgresDatabaseConfig;
      expect(db.dataPath, p.normalize('.serverpod/pgdata'));
    });

    test(
      'when SERVERPOD_DATABASE_DATA_PATH is set then it overrides the file.',
      () {
        var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  dataPath: .serverpod/pgdata
''';

        var config = ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          {...passwords, 'database': 'password'},
          loadYaml(serverpodConfig),
          environment: {'SERVERPOD_DATABASE_DATA_PATH': '/custom/pgdata'},
        );

        final db = config.database! as PostgresDatabaseConfig;
        expect(db.dataPath, p.normalize('/custom/pgdata'));
      },
    );

    test('when dataPath is only whitespace then it is treated as absent.', () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  dataPath: "   "
''';

      var config = ServerpodConfig.loadFromMap(
        runMode,
        serverId,
        {...passwords, 'database': 'password'},
        loadYaml(serverpodConfig),
      );

      final db = config.database! as PostgresDatabaseConfig;
      expect(db.dataPath, isNull);
    });

    test('when dataPath is non-string then ArgumentError is thrown.', () {
      var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  dataPath: true
''';

      expect(
        () => ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          {...passwords, 'database': 'password'},
          loadYaml(serverpodConfig),
        ),
        throwsArgumentError,
      );
    });

    test(
      'when dataPath is present then toString includes the database data path line.',
      () {
        var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  dataPath: .serverpod/pgdata
''';

        var config = ServerpodConfig.loadFromMap(
          runMode,
          serverId,
          {...passwords, 'database': 'password'},
          loadYaml(serverpodConfig),
        );

        expect(config.database.toString(), contains('database data path:'));
      },
    );
  });

  group('Given a Postgres database config with idleCheckAfter', () {
    PostgresDatabaseConfig load(
      String? idleCheckAfter, {
      Map<String, String> environment = const {},
    }) =>
        ServerpodConfig.loadFromMap(
              runMode,
              serverId,
              {...passwords, 'database': 'password'},
              loadYaml('''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  ${idleCheckAfter == null ? '' : 'idleCheckAfter: $idleCheckAfter'}
'''),
              environment: environment,
            ).database!
            as PostgresDatabaseConfig;

    test('when it is omitted then it is null.', () {
      expect(load(null).idleCheckAfter, isNull);
    });

    test('when it is a duration then it is parsed.', () {
      expect(load('1min 30s').idleCheckAfter, const Duration(seconds: 90));
    });

    test(
      'when the environment variable is set then it overrides the file.',
      () {
        final config = load(
          '5min',
          environment: {'SERVERPOD_DATABASE_IDLE_CHECK_AFTER': '30s'},
        );

        expect(config.idleCheckAfter, const Duration(seconds: 30));
      },
    );

    test('when it is not a duration then ArgumentError is thrown.', () {
      expect(() => load('soon'), throwsArgumentError);
    });

    test('when the config is copied then the copies keep it.', () {
      final config = PostgresDatabaseConfig(
        host: 'localhost',
        port: 5432,
        user: 'test',
        password: 'password',
        name: 'testDb',
        dataPath: 'pgdata',
        idleCheckAfter: const Duration(minutes: 5),
      );

      expect(config.withName('other').idleCheckAfter, config.idleCheckAfter);
      expect(config.withPort(5433).idleCheckAfter, config.idleCheckAfter);
      expect(
        config.withResolvedLocalPath('/srv').idleCheckAfter,
        config.idleCheckAfter,
      );
    });

    test('when converting to string then it is included.', () {
      expect(
        load('5min').toString(),
        contains('database idle check after: 0:05:00.000000'),
      );
    });
  });

  group('Given a Postgres database config with pool timeouts', () {
    PostgresDatabaseConfig load({
      String? connectionTimeout,
      String? queryTimeout,
      Map<String, String> environment = const {},
    }) =>
        ServerpodConfig.loadFromMap(
              runMode,
              serverId,
              {...passwords, 'database': 'password'},
              loadYaml('''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  host: localhost
  port: 5432
  name: testDb
  user: test
  ${connectionTimeout == null ? '' : 'connectionTimeout: $connectionTimeout'}
  ${queryTimeout == null ? '' : 'queryTimeout: $queryTimeout'}
'''),
              environment: environment,
            ).database!
            as PostgresDatabaseConfig;

    test('when they are omitted then connectionTimeout is null and '
        'queryTimeout is the default of 1 minute.', () {
      final config = load();

      expect(config.connectionTimeout, isNull);
      expect(config.queryTimeout, const Duration(minutes: 1));
      expect(config.queryTimeout, PostgresDatabaseConfig.defaultQueryTimeout);
    });

    test('when the config is created in code without queryTimeout then it is '
        'the default of 1 minute.', () {
      final config = PostgresDatabaseConfig(
        host: 'localhost',
        port: 5432,
        user: 'test',
        password: 'password',
        name: 'testDb',
      );

      expect(config.queryTimeout, const Duration(minutes: 1));
    });

    test('when they are durations then they are parsed.', () {
      final config = load(connectionTimeout: '2s', queryTimeout: '5min');

      expect(config.connectionTimeout, const Duration(seconds: 2));
      expect(config.queryTimeout, const Duration(minutes: 5));
    });

    test(
      'when the environment variables are set then they override the file.',
      () {
        final config = load(
          connectionTimeout: '10s',
          queryTimeout: '1min',
          environment: {
            'SERVERPOD_DATABASE_CONNECTION_TIMEOUT': '500ms',
            'SERVERPOD_DATABASE_QUERY_TIMEOUT': '30s',
          },
        );

        expect(config.connectionTimeout, const Duration(milliseconds: 500));
        expect(config.queryTimeout, const Duration(seconds: 30));
      },
    );

    test('when connectionTimeout is not a duration then ArgumentError is '
        'thrown.', () {
      expect(() => load(connectionTimeout: 'soon'), throwsArgumentError);
    });

    test('when queryTimeout is not a duration then ArgumentError is '
        'thrown.', () {
      expect(() => load(queryTimeout: 'later'), throwsArgumentError);
    });

    test('when connectionTimeout is zero then ArgumentError naming the key is '
        'thrown.', () {
      expect(
        () => load(connectionTimeout: '0s'),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('connectionTimeout'),
          ),
        ),
      );
    });

    test('when queryTimeout is zero then ArgumentError naming the key is '
        'thrown.', () {
      expect(
        () => load(queryTimeout: '0s'),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('queryTimeout'),
          ),
        ),
      );
    });

    test(
      'when an environment variable sets a timeout to zero then ArgumentError '
      'is thrown.',
      () {
        expect(
          () => load(environment: {'SERVERPOD_DATABASE_QUERY_TIMEOUT': '0s'}),
          throwsArgumentError,
        );
      },
    );

    test('when the config is copied then the copies keep them.', () {
      final config = PostgresDatabaseConfig(
        host: 'localhost',
        port: 5432,
        user: 'test',
        password: 'password',
        name: 'testDb',
        dataPath: 'pgdata',
        connectionTimeout: const Duration(seconds: 2),
        queryTimeout: const Duration(minutes: 5),
      );

      for (final copy in [
        config.withName('other'),
        config.withPort(5433),
        config.withResolvedLocalPath('/srv'),
      ]) {
        expect(copy.connectionTimeout, config.connectionTimeout);
        expect(copy.queryTimeout, config.queryTimeout);
      }
    });

    test('when converting to string then they are included.', () {
      final str = load(
        connectionTimeout: '2s',
        queryTimeout: '5min',
      ).toString();

      expect(str, contains('database connection timeout: 0:00:02.000000'));
      expect(str, contains('database query timeout: 0:05:00.000000'));
    });
  });

  test('Given a SQLite database config '
      'when converting to string '
      'then toString does not mention postgres data path.', () {
    var serverpodConfig = '''
apiServer:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  publicScheme: http
database:
  dialect: sqlite
  filePath: /tmp/serverpod.sqlite
''';

    var config = ServerpodConfig.loadFromMap(
      runMode,
      serverId,
      passwords,
      loadYaml(serverpodConfig),
    );

    expect(config.database.toString(), isNot(contains('database data path')));
  });
}
