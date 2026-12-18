import 'package:code_builder/code_builder.dart';
import 'package:recase/recase.dart';
import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/analyzer/dart/definitions.dart';
import 'package:serverpod_cli/src/generator/dart/library_generators/doc_comments/with_serverpod_doc_comment.dart';
import 'package:serverpod_cli/src/generator/dart/library_generators/library_generator.dart';
import 'package:serverpod_cli/src/generator/dart/library_generators/util/endpoint_generators_util.dart';
import 'package:serverpod_cli/src/generator/dart/protocol_definition_extension.dart';
import 'package:serverpod_cli/src/generator/shared.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';

class ServerTestToolsGenerator {
  final ProtocolDefinition protocolDefinition;
  final GeneratorConfig config;

  ServerTestToolsGenerator({
    required this.protocolDefinition,
    required this.config,
  });

  Library generateTestHelper() {
    var library = LibraryBuilder();

    _addPackageDirectives(library);

    library.body.addAll(
      [
        _buildWithServerpodFunction(),
        _buildPublicTestEndpointsClass(),
        _buildPrivateTestEndpointsClass(),
        if (protocolDefinition.shouldGenerateFutureCalls)
          _buildFutureCallClass(),
      ],
    );

    for (var endpoint in protocolDefinition.endpoints) {
      if (endpoint.isAbstract) continue;
      library.body.add(_buildEndpointClassWithMethodCalls(endpoint));
    }

    for (var futureCall in protocolDefinition.futureCalls) {
      if (futureCall.isAbstract || futureCall.methods.isEmpty) continue;
      library.body.add(_buildFutureCallClassWithMethodCalls(futureCall));
    }

    return library.build();
  }

  void _addPackageDirectives(LibraryBuilder library) {
    var protocolPackageImportPath = [
      'package:${config.name}_server',
      ...config.generatedServeModelPackagePathParts,
      'protocol.dart',
    ].join('/');

    var endpointsPath = [
      'package:${config.name}_server',
      ...config.generatedServeModelPackagePathParts,
      'endpoints.dart',
    ].join('/');

    library.directives.addAll([
      Directive.import(protocolPackageImportPath),
      Directive.import(endpointsPath),
      Directive.export(serverpodTestPublicExportsUrl),
    ]);

    library.ignoreForFile.add('no_leading_underscores_for_local_identifiers');
  }

  Class _buildFutureCallClass() {
    return Class((classBuilder) {
      classBuilder
        ..name = '_FutureCalls'
        ..fields.addAll([
          for (var futureCall in protocolDefinition.futureCalls)
            if (!futureCall.isAbstract && futureCall.methods.isNotEmpty)
              Field(
                (f) => f
                  ..late = true
                  ..name = futureCall.name
                  ..modifier = FieldModifier.final$
                  ..assignment = Code(
                    '_${futureCall.name.pascalCase}FutureCall()',
                  ),
              ),
        ]);
    });
  }

  Class _buildFutureCallClassWithMethodCalls(FutureCallDefinition futureCall) {
    return Class((classBuilder) {
      classBuilder
        ..name = '_${futureCall.name.pascalCase}FutureCall'
        ..methods.addAll([
          for (final method in futureCall.methods)
            _buildFutureCallMethod(method, futureCall),
        ]);
    });
  }

  Method _buildFutureCallMethod(
    FutureCallMethodDefinition method,
    FutureCallDefinition futureCall,
  ) {
    final requiredParameters = method.parameters;
    final optionalParameters = method.parametersPositional;
    final namedParameters = method.parametersNamed;

    return Method(
      (m) => m
        ..name = method.name
        ..modifier = MethodModifier.async
        ..returns = TypeReference(
          (t) => t
            ..symbol = 'Future'
            ..types.add(refer('void')),
        )
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'sessionBuilder'
              ..type = refer('TestSessionBuilder', serverpodTestUrl),
          ),
          for (var param in requiredParameters)
            Parameter(
              (p) => p
                ..name = param.name
                ..type = param.type.reference(
                  true,
                  config: config,
                ),
            ),
        ])
        ..optionalParameters.addAll([
          for (var param in optionalParameters)
            Parameter(
              (p) => p
                ..named = false
                ..name = param.name
                ..defaultTo = param.defaultValue != null
                    ? Code(param.defaultValue!)
                    : null
                ..type = param.type.reference(
                  true,
                  config: config,
                ),
            ),
          for (var param in namedParameters)
            Parameter(
              (p) => p
                ..named = true
                ..required = param.required
                ..name = param.name
                ..defaultTo = param.defaultValue != null
                    ? Code(param.defaultValue!)
                    : null
                ..type = param.type.reference(
                  true,
                  config: config,
                ),
            ),
        ])
        ..body = Block.of([
          _buildFutureCallMethodSerializableModel(method),

          refer('var _localUniqueSession')
              .assign(
                refer('sessionBuilder')
                    .asA(refer('InternalTestSessionBuilder', serverpodTestUrl))
                    .property('internalBuild')
                    .call([]),
              )
              .statement,
          const Code('try {'),
          refer(
                _getFutureCallClassName(futureCall.name, method.name),
                'package:${config.serverPackage}/src/generated/future_calls.dart',
              )
              .call([])
              .property('invoke')
              .call(
                [
                  refer('_localUniqueSession'),
                  if (method.futureCallMethodParameter != null)
                    refer('object')
                  else if (requiredParameters.isNotEmpty)
                    refer(requiredParameters.first.name)
                  else
                    refer('null'),
                ],
              )
              .awaited
              .statement,
          const Code('} finally {'),
          refer(
            '_localUniqueSession',
          ).property('close').call([]).awaited.statement,
          const Code('}'),
        ]),
    );
  }

  Code _buildFutureCallMethodSerializableModel(
    FutureCallMethodDefinition method,
  ) {
    String? filePath;
    if (method.futureCallMethodParameter != null) {
      filePath = TypeDefinition.getRef(
        method.futureCallMethodParameter!.toSerializableModel(),
      );
    }

    return Block.of([
      if (method.futureCallMethodParameter != null)
        refer('var object')
            .assign(
              refer(
                method.futureCallMethodParameter!.type.className,
                'package:${config.serverPackage}/src/generated/$filePath',
              ).call(
                [],
                {
                  for (final param in method.allParameters)
                    param.name: refer(param.name),
                },
              ),
            )
            .statement,
    ]);
  }

  String _getFutureCallClassName(String futureCallName, [String? methodName]) {
    final buffer = StringBuffer()
      ..write(futureCallName.pascalCase)
      ..write(methodName == null ? '' : methodName.pascalCase)
      ..write('FutureCall');

    return buffer.toString();
  }

  Class _buildEndpointClassWithMethodCalls(EndpointDefinition endpoint) {
    // Unused fields result in analyzer warnings in the generated code
    bool classNeedsFields = endpoint.methods.isNotEmpty;
    List<Field> classFields = classNeedsFields
        ? [
            Field(
              (fieldBuilder) {
                fieldBuilder
                  ..name = '_endpointDispatch'
                  ..modifier = FieldModifier.final$
                  ..type = refer('EndpointDispatch', serverpodUrl(true));
              },
            ),
            Field((fieldBuilder) {
              fieldBuilder
                ..name = '_serializationManager'
                ..modifier = FieldModifier.final$
                ..type = refer('SerializationManager', serverpodUrl(true));
            }),
          ]
        : [];

    return Class((classBuilder) {
      classBuilder
        ..name = '_${endpoint.className}'
        ..fields.addAll(classFields)
        ..constructors.add(
          Constructor(
            (constructorBuilder) {
              constructorBuilder.requiredParameters.addAll(
                [
                  Parameter(
                    (p) => p
                      ..name = '_endpointDispatch'
                      ..toThis = classNeedsFields,
                  ),
                  Parameter(
                    (p) => p
                      ..name = '_serializationManager'
                      ..toThis = classNeedsFields,
                  ),
                ],
              );
            },
          ),
        );

      classBuilder.methods.addAll(
        [
          for (var method in endpoint.methods)
            _buildEndpointMethod(method, endpoint),
        ],
      );
    });
  }

  Method _buildEndpointMethod(
    MethodDefinition method,
    EndpointDefinition endpoint,
  ) {
    return Method(
      (methodBuilder) {
        bool returnsStream = method.returnType.isStreamType;
        bool hasStreamParameter = method.allParameters.any(
          (p) => p.type.isStreamType,
        );

        methodBuilder
          ..name = method.name
          ..returns = method.returnType.reference(true, config: config)
          ..modifier = returnsStream ? null : MethodModifier.async
          ..requiredParameters.addAll(
            [
              Parameter(
                (p) => p
                  ..name = 'sessionBuilder'
                  ..type = refer('TestSessionBuilder', serverpodTestUrl),
              ),
              for (var parameter in method.parameters)
                Parameter(
                  (p) => p
                    ..name = parameter.name
                    ..type = parameter.type.reference(true, config: config)
                    ..annotations.addAll(
                      buildParameterAnnotations(parameter),
                    ),
                ),
            ],
          )
          ..optionalParameters.addAll(
            [
              for (var parameter in method.parametersPositional)
                Parameter(
                  (p) => p
                    ..name = parameter.name
                    ..type = parameter.type.reference(true, config: config)
                    ..named = false
                    ..annotations.addAll(
                      buildParameterAnnotations(parameter),
                    ),
                ),
              for (var parameter in method.parametersNamed)
                Parameter(
                  (p) => p
                    ..name = parameter.name
                    ..type = parameter.type.reference(true, config: config)
                    ..named = true
                    ..required = parameter.required
                    ..annotations.addAll(
                      buildParameterAnnotations(parameter),
                    ),
                ),
            ],
          );

        // Add deprecated annotations if present
        methodBuilder.annotations.addAll(buildEndpointCallAnnotations(method));

        methodBuilder.body = returnsStream || hasStreamParameter
            ? _buildEndpointStreamMethodCall(
                endpoint,
                method,
                hasStreamParameter: hasStreamParameter,
                returnsStream: returnsStream,
              )
            : _buildEndpointMethodCall(endpoint, method);
      },
    );
  }

  Code _buildEndpointMethodCall(
    EndpointDefinition endpoint,
    MethodDefinition method,
  ) {
    var protocolRef = refer(
      'Protocol',
      'package:${config.serverPackage}/src/generated/protocol.dart',
    );

    Spec handleParameter(ParameterDefinition parameterDef) {
      if (parameterDef.type.isRecordType) {
        return protocolRef.call([]).property(mapRecordToJsonFuncName).call([
          refer(parameterDef.name),
        ]).code;
      }

      if (parameterDef.type.returnsRecordInContainer ||
          parameterDef.type.containsNonStringKeyedMap) {
        return Block.of([
          if (parameterDef.type.nullable)
            Code('${parameterDef.name} == null ? null :'),
          protocolRef.call([]).property(mapContainerToJsonFunctionName).call([
            refer(parameterDef.name),
          ]).code,
        ]);
      }

      return refer(parameterDef.name);
    }

    var closure = Method(
      (methodBuilder) => methodBuilder
        ..modifier = MethodModifier.async
        ..body = Block.of([
          refer('var _localUniqueSession')
              .assign(
                refer('sessionBuilder')
                    .asA(refer('InternalTestSessionBuilder', serverpodTestUrl))
                    .property('internalBuild')
                    .call([], {
                      'endpoint': literalString(endpoint.name),
                      'method': literalString(method.name),
                    }),
              )
              .statement,
          const Code('try {'),
          refer('var _localCallContext')
              .assign(
                refer(
                  '_endpointDispatch',
                ).awaited.property('getMethodCallContext').call([], {
                  'createSessionCallback': Method(
                    (methodBuilder) => methodBuilder
                      ..requiredParameters.add(
                        Parameter((p) => p..name = '_'),
                      )
                      ..body = refer('_localUniqueSession').code,
                  ).closure,
                  'endpointPath': literalString(endpoint.name),
                  'methodName': literalString(method.name),
                  'parameters': refer('testObjectToJson', serverpodTestUrl)
                      .call([
                        literalMap({
                          for (var parameter in method.allParameters)
                            literalString(parameter.name): handleParameter(
                              parameter,
                            ),
                        }),
                      ]),
                  'serializationManager': refer('_serializationManager'),
                }),
              )
              .statement,
          refer('var _localReturnValue')
              .assign(
                refer('_localCallContext')
                    .property('method')
                    .property('call')
                    .call([
                      refer('_localUniqueSession'),
                      refer('_localCallContext').property('arguments'),
                    ])
                    .transformReturnType(method.returnType, config: config)
                    .awaited,
              )
              .statement,
          refer('_localReturnValue').returned.statement,
          const Code('} finally {'),
          refer(
            '_localUniqueSession',
          ).property('close').call([]).awaited.statement,
          const Code('}'),
        ])
        ..returns,
    ).closure;

    return refer(
      'callAwaitableFunctionAndHandleExceptions',
      serverpodTestUrl,
    ).call([closure]).returned.statement;
  }

  Code _buildEndpointStreamMethodCall(
    EndpointDefinition endpoint,
    MethodDefinition method, {
    required bool hasStreamParameter,
    required bool returnsStream,
  }) {
    var parameters = method.allParameters
        .where((p) => !p.type.isStreamType)
        .toList();
    var streamParameters = method.allParameters
        .where((p) => p.type.isStreamType)
        .toList();

    var closure = Method(
      (methodBuilder) => methodBuilder
        ..modifier = MethodModifier.async
        ..body = Block.of([
          refer('var _localUniqueSession')
              .assign(
                refer('sessionBuilder')
                    .asA(refer('InternalTestSessionBuilder', serverpodTestUrl))
                    .property('internalBuild')
                    .call([], {
                      'endpoint': literalString(endpoint.name),
                      'method': literalString(method.name),
                    }),
              )
              .statement,
          refer('var _localCallContext')
              .assign(
                refer(
                  '_endpointDispatch',
                ).awaited.property('getMethodStreamCallContext').call([], {
                  'createSessionCallback': Method(
                    (methodBuilder) => methodBuilder
                      ..requiredParameters.add(
                        Parameter((p) => p..name = '_'),
                      )
                      ..body = refer('_localUniqueSession').code,
                  ).closure,
                  'endpointPath': literalString(endpoint.name),
                  'methodName': literalString(method.name),
                  'arguments': literalMap({
                    for (var parameter in parameters)
                      literalString(parameter.name): parameter
                          .methodArgumentSerializationCode(config: config),
                  }),
                  'requestedInputStreams': literalList(
                    streamParameters.map((p) => p.name),
                  ),
                  'serializationManager': refer('_serializationManager'),
                }),
              )
              .statement,
          refer('_localTestStreamManager')
              .property('callStreamMethod')
              .call([
                refer('_localCallContext'),
                refer('_localUniqueSession'),
                literalMap({
                  for (var parameter in streamParameters)
                    literalString(parameter.name): refer(parameter.name).code,
                }),
              ])
              .awaited
              .statement,
          if (hasStreamParameter && !returnsStream)
            refer('_localTestStreamManager')
                .property('outputStreamController')
                .property('stream')
                .returned
                .statement,
        ])
        ..returns,
    ).closure;

    var testStreamManagerType = TypeReference((b) {
      var typeRef = b
        ..symbol = 'TestStreamManager'
        ..url = serverpodTestUrl;
      typeRef.types.add(
        method.returnType.generics.first.reference(true, config: config),
      );
    });

    var streamManagerInstance = testStreamManagerType.newInstance([]);

    var streamManagerDeclaration = refer(
      'var _localTestStreamManager',
    ).assign(streamManagerInstance).statement;

    if (returnsStream) {
      return Block.of([
        streamManagerDeclaration,
        refer('callStreamFunctionAndHandleExceptions', serverpodTestUrl).call([
          closure,
          refer('_localTestStreamManager').property('outputStreamController'),
        ]).statement,
        refer('_localTestStreamManager')
            .property('outputStreamController')
            .property('stream')
            .returned
            .statement,
      ]);
    }

    return Block.of([
      streamManagerDeclaration,
      refer(
        'callAwaitableFunctionWithStreamInputAndHandleExceptions',
        serverpodTestUrl,
      ).call([closure]).returned.statement,
    ]);
  }

  Class _buildPrivateTestEndpointsClass() {
    return Class((classBuilder) {
      classBuilder
        ..name = '_InternalTestEndpoints'
        ..extend = refer('TestEndpoints')
        ..implements.add(refer('InternalTestEndpoints', serverpodTestUrl))
        ..methods.add(
          Method(
            (methodBuilder) {
              methodBuilder
                ..name = 'initialize'
                ..returns = refer('void')
                ..annotations.add(refer('override'))
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'serializationManager'
                      ..type = refer(
                        'SerializationManager',
                        serverpodUrl(true),
                      ),
                  ),
                )
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'endpoints'
                      ..type = refer('EndpointDispatch', serverpodUrl(true)),
                  ),
                )
                ..body = Block.of(
                  [
                    for (var endpoint in protocolDefinition.endpoints)
                      if (!endpoint.isAbstract)
                        refer(endpoint.name)
                            .assign(
                              refer('_${endpoint.className}').newInstance(
                                [
                                  refer('endpoints'),
                                  refer('serializationManager'),
                                ],
                              ),
                            )
                            .statement,
                  ],
                );
            },
          ),
        );
    });
  }

  Class _buildPublicTestEndpointsClass() {
    return Class((classBuilder) {
      classBuilder.name = 'TestEndpoints';

      if (protocolDefinition.shouldGenerateFutureCalls) {
        classBuilder.fields.add(
          Field(
            (fieldBuilder) {
              fieldBuilder
                ..name = 'futureCalls'
                ..late = true
                ..modifier = FieldModifier.final$
                ..assignment = Block.of([
                  const Code('_FutureCalls()'),
                ]);
            },
          ),
        );
      }

      for (var endpoint in protocolDefinition.endpoints) {
        if (endpoint.isAbstract) continue;
        classBuilder.fields.add(
          Field(
            (fieldBuilder) {
              fieldBuilder
                ..name = endpoint.name
                ..modifier = FieldModifier.final$
                ..type = refer('_${endpoint.className}')
                ..late = true;
            },
          ),
        );
      }
    });
  }

  Method _buildWithServerpodFunction() {
    var optionalParameters = [
      Parameter(
        (p) => p
          ..name = 'runMode'
          ..named = true
          ..type = refer('String?'),
      ),
      Parameter(
        (p) => p
          ..name = 'enableSessionLogging'
          ..named = true
          ..type = refer('bool?'),
      ),
      Parameter(
        (p) => p
          ..name = 'serverpodLoggingMode'
          ..named = true
          ..type = refer('ServerpodLoggingMode?', serverpodUrl(true)),
      ),
      Parameter(
        (p) => p
          ..name = 'configOverride'
          ..named = true
          ..type = FunctionType(
            (f) => f
              ..isNullable = true
              ..returnType = TypeReference(
                (t) => t
                  ..symbol = 'ServerpodConfig'
                  ..url = serverpodUrl(true)
                  ..isNullable = false,
              )
              ..requiredParameters.add(
                TypeReference(
                  (t) => t
                    ..symbol = 'ServerpodConfig'
                    ..url = serverpodUrl(true)
                    ..isNullable = false,
                ),
              ),
          ),
      ),
      Parameter(
        (p) => p
          ..name = 'beforeServerpodStart'
          ..named = true
          ..type = FunctionType(
            (f) => f
              ..isNullable = true
              ..returnType = refer('void')
              ..requiredParameters.add(
                refer('Serverpod', serverpodUrl(true)),
              ),
          ),
      ),
      Parameter(
        (p) => p
          ..name = 'testGroupTagsOverride'
          ..named = true
          ..type = refer('List<String>?'),
      ),
      Parameter(
        (p) => p
          ..name = 'serverpodStartTimeout'
          ..named = true
          ..type = refer('Duration?'),
      ),
      Parameter(
        (p) => p
          ..name = 'testServerOutputMode'
          ..named = true
          ..type = refer('TestServerOutputMode?', serverpodTestUrl),
      ),
      Parameter(
        (p) => p
          ..name = 'experimentalFeatures'
          ..named = true
          ..type = refer('ExperimentalFeatures?', serverpodUrl(true)),
      ),
      Parameter(
        (p) => p
          ..name = 'serverDirectory'
          ..named = true
          ..type = refer('Directory?', 'dart:io'),
      ),
      if (config.isDatabaseEnabled) ...[
        Parameter(
          (p) => p
            ..name = 'rollbackDatabase'
            ..named = true
            ..type = refer('RollbackDatabase?', serverpodTestUrl),
        ),
        Parameter(
          (p) => p
            ..name = 'applyMigrations'
            ..named = true
            ..type = refer('bool?'),
        ),
        Parameter(
          (p) => p
            ..name = 'ephemeralDatabase'
            ..named = true
            ..type = refer('bool?'),
        ),
        Parameter(
          (p) => p
            ..name = 'databaseInterceptor'
            ..named = true
            ..type = refer('DatabaseInterceptor?', serverpodUrl(true)),
        ),
        Parameter(
          (p) => p
            ..name = 'runtimeParametersBuilder'
            ..named = true
            ..type = refer('RuntimeParametersListBuilder?', serverpodUrl(true)),
        ),
      ],
    ]..sort(_sortParameterByName);

    return Method((methodBuilder) {
      methodBuilder
        ..docs.add(
          buildWithServerpodDocComments(
            optionalParameters.map((p) => p.name).toList(),
          ),
        )
        ..name = 'withServerpod'
        ..returns = refer('void')
        ..annotations.add(refer('isTestGroup', serverpodTestUrl))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'testGroupName'
              ..type = refer('String'),
          ),
          Parameter(
            (p) => p
              ..name = 'testClosure'
              ..type = refer('TestClosure<TestEndpoints>', serverpodTestUrl),
          ),
        ])
        ..optionalParameters.addAll(optionalParameters)
        ..body =
            refer(
                  'buildWithServerpod<_InternalTestEndpoints>',
                  serverpodTestUrl,
                )
                .call(
                  [
                    refer('testGroupName'),
                    refer('TestServerpod', serverpodTestUrl).newInstance(
                      [],
                      {
                        'testEndpoints': refer(
                          '_InternalTestEndpoints',
                        ).newInstance([]),
                        'endpoints': refer('Endpoints').newInstance([]),
                        'serializationManager': refer(
                          'Protocol',
                        ).newInstance([]),
                        'runMode': refer('runMode'),
                        'applyMigrations': config.isDatabaseEnabled
                            ? refer('applyMigrations')
                            : literalBool(false),
                        if (config.isDatabaseEnabled)
                          'ephemeralDatabase': refer('ephemeralDatabase'),
                        'isDatabaseEnabled': literalBool(
                          config.isDatabaseEnabled,
                        ),
                        'serverpodLoggingMode': refer('serverpodLoggingMode'),
                        'testServerOutputMode': refer('testServerOutputMode'),
                        'serverDirectory': refer('serverDirectory'),
                        'experimentalFeatures': refer('experimentalFeatures'),
                        'configOverride': refer('configOverride'),
                        'beforeServerpodStart': refer(
                          'beforeServerpodStart',
                        ),
                        if (config.isDatabaseEnabled)
                          'runtimeParametersBuilder': refer(
                            'runtimeParametersBuilder',
                          ),
                        if (config.isDatabaseEnabled)
                          'databaseInterceptor': refer('databaseInterceptor'),
                      },
                    ),
                  ],
                  {
                    'maybeRollbackDatabase': config.isDatabaseEnabled
                        ? refer('rollbackDatabase')
                        : refer(
                            'RollbackDatabase',
                            serverpodTestUrl,
                          ).property('disabled'),
                    'maybeEnableSessionLogging': refer('enableSessionLogging'),
                    'maybeTestGroupTagsOverride': refer(
                      'testGroupTagsOverride',
                    ),
                    'maybeServerpodStartTimeout': refer(
                      'serverpodStartTimeout',
                    ),
                    'maybeTestServerOutputMode': refer('testServerOutputMode'),
                  },
                )
                .call([
                  refer('testClosure'),
                ])
                .statement;
    });
  }

  int _sortParameterByName(Parameter a, Parameter b) =>
      a.name.compareTo(b.name);
}

extension on ParameterDefinition {
  /// Returns the tests tools serialization code for arguments
  ///
  /// Records and record-containing containers need to be mapped to their JSON (Map) representation,
  /// whereas models and primitives can be returned verbatim.
  Code methodArgumentSerializationCode({required GeneratorConfig config}) {
    var protocolRef = refer(
      'Protocol',
      'package:${config.serverPackage}/src/generated/protocol.dart',
    );

    if (type.isRecordType) {
      return refer('jsonDecode', 'dart:convert').call([
        refer(
          'SerializationManager',
          serverpodUrl(true),
        ).property('encode').call([
          protocolRef.call([]).property(mapRecordToJsonFuncName).call([
            refer(name),
          ]),
        ]),
      ]).code;
    } else if (type.returnsRecordInContainer) {
      return Block.of([
        if (type.nullable) Code('$name == null ? null :'),
        refer('jsonDecode', 'dart:convert').call([
          refer(
            'SerializationManager',
            serverpodUrl(true),
          ).property('encode').call([
            protocolRef.call([]).property(mapContainerToJsonFunctionName).call([
              refer(name),
            ]),
          ]),
        ]).code,
      ]);
    } else if ((!autoSerializedTypes.contains(type.className) &&
        !extensionSerializedTypes.contains(type.className))) {
      return refer('jsonDecode', 'dart:convert').call([
        refer(
          'SerializationManager',
          serverpodUrl(true),
        ).property('encode').call([refer(name)]),
      ]).code;
    } else {
      return refer(name).code;
    }
  }
}

extension on Expression {
  /// Converts nested values to JSON-compatible objects for the protocol.
  Expression serializeForProtocol() {
    return refer('jsonDecode', 'dart:convert').call([
      refer(
        'SerializationManager',
        serverpodUrl(true),
      ).property('encodeForProtocol').call([this]),
    ]);
  }

  /// Adds deserialization for record and non-String map return types if needed,
  /// else cast into the desired return type.
  Expression transformReturnType(
    TypeDefinition returnType, {
    required GeneratorConfig config,
  }) {
    if (returnType.isFutureType &&
        (returnType.generics.single.isRecordType ||
            returnType.generics.single.returnsRecordInContainer)) {
      var protocolRef = refer(
        'Protocol',
        'package:${config.serverPackage}/src/generated/protocol.dart',
      );

      return property('then').call([
        CodeExpression(
          Block.of([
            const Code('(record) => '),
            protocolRef
                .newInstance([])
                .property('deserialize')
                .call(
                  [refer('record').serializeForProtocol()],
                  {},
                  [returnType.generics.single.reference(true, config: config)],
                )
                .code,
          ]),
        ),
      ]);
    } else if (returnType.isFutureType &&
        returnType.generics.single.isMapType &&
        returnType.generics.single.generics.first.className != 'String') {
      var protocolRef = refer(
        'Protocol',
        'package:${config.serverPackage}/src/generated/protocol.dart',
      );

      return property('then').call([
        CodeExpression(
          Block.of([
            const Code('(map) => '),
            protocolRef
                .newInstance([])
                .property('deserialize')
                .call(
                  [refer('map').serializeForProtocol()],
                  {},
                  [returnType.generics.single.reference(true, config: config)],
                )
                .code,
          ]),
        ),
      ]);
    }

    if (returnType.isFutureType &&
        returnType.generics.single.className == 'dynamic') {
      return this;
    }

    return asA(returnType.reference(true, config: config));
  }
}
