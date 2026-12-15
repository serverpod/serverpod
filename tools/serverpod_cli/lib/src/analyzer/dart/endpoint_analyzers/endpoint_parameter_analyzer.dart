import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/analyzer/code_analysis_collector.dart';
import 'package:serverpod_cli/src/analyzer/dart/definitions.dart';
import 'package:serverpod_cli/src/analyzer/dart/element_extensions.dart';
import 'package:serverpod_cli/src/analyzer/dart/endpoint_analyzers/annotation.dart';
import 'package:serverpod_cli/src/analyzer/dart/future_call_analyzers/future_call_retry_policy_analyzer.dart';
import 'package:serverpod_cli/src/analyzer/dart/keywords.dart';
import 'package:serverpod_cli/src/analyzer/dart/parameters.dart';
import 'package:serverpod_cli/src/generator/types.dart';
import 'package:serverpod_cli/src/util/type_validators.dart';

abstract class EndpointParameterAnalyzer {
  /// Parses a [ParameterElement] into a [ParameterDefinition].
  /// Assumes that the [ParameterElement] is a valid endpoint parameter.
  static Parameters parse(
    List<FormalParameterElement> parameters,
  ) {
    var requiredParameters = <ParameterDefinition>[];
    var positionalParameters = <ParameterDefinition>[];
    var namedParameters = <ParameterDefinition>[];

    var filteredParameters = parameters.withoutSessionParameter;
    for (var parameter in filteredParameters) {
      var defaultValue = _clientCompatibleDefaultValue(parameter);
      var definition = ParameterDefinition(
        name: parameter.name!,
        required: _isRequired(
          parameter,
          hasClientCompatibleDefaultValue: defaultValue != null,
        ),
        type: TypeDefinition.fromDartType(parameter.type),
        defaultValue: defaultValue,
        annotations: parameter.endpointAnnotations,
      );

      if (parameter.isRequiredPositional) {
        requiredParameters.add(definition);
      } else if (parameter.isOptionalPositional) {
        positionalParameters.add(definition);
      } else if (parameter.isNamed) {
        namedParameters.add(definition);
      }
    }

    return Parameters(
      required: requiredParameters,
      positional: positionalParameters,
      named: namedParameters,
    );
  }

  /// Validates a list of [ParameterElement] and returns a list of errors.
  static List<SourceSpanSeverityException> validate(
    List<FormalParameterElement> parameters,
    List<TypeDefinition> extraClasses,
    List<SerializableModelDefinition> models,
  ) {
    List<SourceSpanSeverityException> exceptions = [];

    if (!parameters.isFirstRequiredParameterSession) {
      exceptions.add(
        SourceSpanSeverityException(
          'The first parameter of an endpoint method must be a required positional parameter of type "Session".',
          parameters.first.span,
          severity: SourceSpanSeverity.error,
        ),
      );
      return exceptions;
    }

    if (parameters.isSessionParameterNullable) {
      exceptions.add(
        SourceSpanSeverityException(
          'The "Session" argument in an endpoint method does not have to be nullable, consider making it non-nullable.',
          parameters.first.span,
          severity: SourceSpanSeverity.hint,
        ),
      );
    }

    exceptions.addAll(
      parameters.map((parameter) {
        var type = parameter.type;
        if (type.isDartAsyncFuture) {
          return SourceSpanSeverityException(
            'The type "Future" is not a supported endpoint parameter type.',
            parameter.span,
          );
        }

        if (type.isDartAsyncStream && type is ParameterizedType) {
          if (type.nullabilitySuffix != NullabilitySuffix.none) {
            return SourceSpanSeverityException(
              'Nullable parameters of the type "Stream" are not supported.',
              parameter.span,
            );
          }

          var typeArguments = type.typeArguments;
          if (typeArguments.length != 1) {
            // Streams only allow a single generic so this case is only here for safety.
            return SourceSpanSeverityException(
              'The type "Stream" must have exactly one type argument. E.g. Stream<String>.',
              parameter.span,
            );
          }
          var innerType = typeArguments[0];
          if (innerType is VoidType) {
            return SourceSpanSeverityException(
              'The type "Stream" does not support void generic type.',
              parameter.span,
            );
          }
        }

        final TypeDefinition typeDefinition;
        try {
          typeDefinition = TypeDefinition.fromDartType(parameter.type);
        } on FromDartTypeClassNameException catch (e) {
          return SourceSpanSeverityException(
            'The type "${e.type}" is not a supported endpoint parameter type.',
            parameter.span,
          );
        }

        if (parameter.type.element?.displayName == Keyword.sessionClassName) {
          return null;
        }

        var retryPolicyClassName =
            FutureCallRetryPolicyAnalyzer.findRetryPolicyClassName(type);
        if (retryPolicyClassName != null) {
          return SourceSpanSeverityException(
            'The type "$retryPolicyClassName" is a future call retry policy. '
            'Retry policies are server-only, so they can\'t be used as '
            'endpoint parameters.',
            parameter.span,
          );
        }

        if (!TypeValidators.isValidType(
          typeDefinition,
          TypeValidationOptions(
            extraClasses: extraClasses,
            models: models,
            allowSerializableGenerics: true,
            allowStreamType: true,
          ),
        )) {
          var typeName = typeDefinition.className;
          return SourceSpanSeverityException(
            'The type has an invalid datatype "$typeName". If this is a '
            'custom model, make sure it is added to config/generator.yaml so '
            'Serverpod can generate the necessary serialization code.',
            parameter.span,
          );
        }

        if (_hasUncopiedDefault(parameter)) {
          var nullableExplanation =
              parameter.type.nullabilitySuffix == NullabilitySuffix.question
              ? ' When the argument is omitted, the client sends null instead '
                    'of using the server default.'
              : '';
          return SourceSpanSeverityException(
            'The default value for parameter "${parameter.name}" cannot be '
            'copied to the generated client, so the generated client cannot '
            'apply the server default.$nullableExplanation',
            parameter.span,
            severity: SourceSpanSeverity.warning,
            isFatal: false,
          );
        }

        return null;
      }).whereType<SourceSpanSeverityException>(),
    );

    return exceptions;
  }

  static bool _hasUncopiedDefault(FormalParameterElement parameter) {
    return parameter.defaultValueCode != null &&
        _clientCompatibleDefaultValue(parameter) == null;
  }

  static bool _isRequired(
    FormalParameterElement parameter, {
    required bool hasClientCompatibleDefaultValue,
  }) {
    if (parameter.isRequiredPositional) {
      return true;
    }

    if (parameter.isRequiredNamed) {
      return true;
    }

    if (parameter.isNamed &&
        parameter.type.nullabilitySuffix == NullabilitySuffix.none &&
        !hasClientCompatibleDefaultValue) {
      return true;
    }

    return false;
  }

  /// Returns the default value source when it can be emitted verbatim in a
  /// generated client library.
  ///
  /// Client libraries only import core Dart symbols unprefixed. References to
  /// constants, enums, or classes declared by the server project (or another
  /// package) would not resolve in the generated client, so those defaults
  /// keep the previous client-side behavior.
  static String? _clientCompatibleDefaultValue(
    FormalParameterElement parameter,
  ) {
    var defaultValue = parameter.defaultValueCode;
    var initializer = parameter.constantInitializer;
    if (defaultValue == null || initializer == null) return null;

    var visitor = _ClientCompatibleDefaultValueVisitor();
    initializer.accept(visitor);
    return visitor.referencesNonCoreSymbol ? null : defaultValue;
  }
}

class _ClientCompatibleDefaultValueVisitor extends RecursiveAstVisitor<void> {
  bool referencesNonCoreSymbol = false;

  @override
  void visitImportPrefixReference(ImportPrefixReference node) {
    referencesNonCoreSymbol = true;
    super.visitImportPrefixReference(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.parent is! Label) {
      var element = node.element;
      if (element == null || element.library?.isDartCore != true) {
        referencesNonCoreSymbol = true;
      }
    }
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitNamedType(NamedType node) {
    var element = node.element;
    if (element == null) {
      if (node.name.lexeme != 'dynamic' && node.name.lexeme != 'void') {
        referencesNonCoreSymbol = true;
      }
    } else if (element.library?.isDartCore != true) {
      referencesNonCoreSymbol = true;
    }
    super.visitNamedType(node);
  }
}
