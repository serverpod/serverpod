import 'package:serverpod_cli/src/analyzer/dart/definitions.dart';

typedef _ForcedRequiredParameter = (
  String filePath,
  String className,
  String methodName,
  String parameterName,
);

/// Aligns generated requiredness across endpoint inheritance chains.
///
/// Dart does not allow an override to make an optional named parameter
/// required. A server override can use a default value that cannot be copied
/// to the client, which makes the child generated required even when its
/// parent has a copied default. In that case the parent's copied default is
/// suppressed so the generated client override remains valid.
abstract class EndpointInheritanceDefaultNormalizer {
  static List<EndpointDefinition> normalize(
    List<EndpointDefinition> endpoints,
  ) {
    var endpointForest = _endpointForest(endpoints);
    var forcedRequiredParameters = _findForcedRequiredParameters(
      endpointForest,
    );
    if (forcedRequiredParameters.isEmpty) return endpoints;

    var copies = <EndpointDefinition, EndpointDefinition>{};
    return endpoints
        .map(
          (endpoint) => _copyEndpoint(
            endpoint,
            forcedRequiredParameters,
            copies,
          ),
        )
        .toList();
  }

  static List<EndpointDefinition> _endpointForest(
    List<EndpointDefinition> endpoints,
  ) {
    var forest = <EndpointDefinition>[];
    var visited = <EndpointDefinition>{};

    void addEndpoint(EndpointDefinition endpoint) {
      if (!visited.add(endpoint)) return;
      forest.add(endpoint);
      var parent = endpoint.extendsClass;
      if (parent != null) addEndpoint(parent);
    }

    endpoints.forEach(addEndpoint);
    return forest;
  }

  static Set<_ForcedRequiredParameter> _findForcedRequiredParameters(
    List<EndpointDefinition> endpointForest,
  ) {
    var forcedRequired = <_ForcedRequiredParameter>{};
    var changed = true;

    while (changed) {
      changed = false;
      for (var endpoint in endpointForest) {
        for (var method in endpoint.methods) {
          var parentMethod = _findParentMethod(endpoint, method.name);
          if (parentMethod == null) continue;

          for (var childParameter in method.parametersNamed) {
            var parentParameter = _findNamedParameter(
              parentMethod.method,
              childParameter.name,
            );
            if (parentParameter == null) continue;

            var childKey = _parameterKey(endpoint, method, childParameter);
            var parentKey = _parameterKey(
              parentMethod.endpoint,
              parentMethod.method,
              parentParameter,
            );

            if (_isRequired(childParameter, childKey, forcedRequired) &&
                !_isRequired(parentParameter, parentKey, forcedRequired)) {
              changed |= forcedRequired.add(parentKey);
            }
          }
        }
      }
    }

    return forcedRequired;
  }

  static bool _isRequired(
    ParameterDefinition parameter,
    _ForcedRequiredParameter key,
    Set<_ForcedRequiredParameter> forcedRequired,
  ) {
    return parameter.required || forcedRequired.contains(key);
  }

  static ({EndpointDefinition endpoint, MethodDefinition method})?
  _findParentMethod(EndpointDefinition endpoint, String methodName) {
    var parent = endpoint.extendsClass;
    while (parent != null) {
      for (var method in parent.methods) {
        if (method.name == methodName) {
          return (endpoint: parent, method: method);
        }
      }
      parent = parent.extendsClass;
    }
    return null;
  }

  static ParameterDefinition? _findNamedParameter(
    MethodDefinition method,
    String parameterName,
  ) {
    for (var parameter in method.parametersNamed) {
      if (parameter.name == parameterName) return parameter;
    }
    return null;
  }

  static _ForcedRequiredParameter _parameterKey(
    EndpointDefinition endpoint,
    MethodDefinition method,
    ParameterDefinition parameter,
  ) {
    return (endpoint.filePath, endpoint.className, method.name, parameter.name);
  }

  static EndpointDefinition _copyEndpoint(
    EndpointDefinition endpoint,
    Set<_ForcedRequiredParameter> forcedRequiredParameters,
    Map<EndpointDefinition, EndpointDefinition> copies,
  ) {
    var existingCopy = copies[endpoint];
    if (existingCopy != null) return existingCopy;

    var parent = endpoint.extendsClass;
    var copiedEndpoint = EndpointDefinition(
      name: endpoint.name,
      documentationComment: endpoint.documentationComment,
      methods: endpoint.methods
          .map(
            (method) => _copyMethod(
              endpoint,
              method,
              forcedRequiredParameters,
            ),
          )
          .toList(),
      className: endpoint.className,
      filePath: endpoint.filePath,
      annotations: endpoint.annotations,
      isAbstract: endpoint.isAbstract,
      extendsClass: parent == null
          ? null
          : _copyEndpoint(parent, forcedRequiredParameters, copies),
    );
    copies[endpoint] = copiedEndpoint;
    return copiedEndpoint;
  }

  static MethodDefinition _copyMethod(
    EndpointDefinition endpoint,
    MethodDefinition method,
    Set<_ForcedRequiredParameter> forcedRequiredParameters,
  ) {
    var parametersNamed = method.parametersNamed
        .map(
          (parameter) => _copyParameter(
            endpoint,
            method,
            parameter,
            forcedRequiredParameters,
          ),
        )
        .toList();

    if (method is MethodCallDefinition) {
      return MethodCallDefinition(
        name: method.name,
        documentationComment: method.documentationComment,
        annotations: method.annotations,
        parameters: method.parameters,
        parametersPositional: method.parametersPositional,
        parametersNamed: parametersNamed,
        returnType: method.returnType,
      );
    }

    if (method is MethodStreamDefinition) {
      return MethodStreamDefinition(
        name: method.name,
        documentationComment: method.documentationComment,
        annotations: method.annotations,
        parameters: method.parameters,
        parametersPositional: method.parametersPositional,
        parametersNamed: parametersNamed,
        returnType: method.returnType,
      );
    }

    throw ArgumentError('Unknown method definition type: $method');
  }

  static ParameterDefinition _copyParameter(
    EndpointDefinition endpoint,
    MethodDefinition method,
    ParameterDefinition parameter,
    Set<_ForcedRequiredParameter> forcedRequiredParameters,
  ) {
    if (!forcedRequiredParameters.contains(
      _parameterKey(endpoint, method, parameter),
    )) {
      return parameter;
    }

    return ParameterDefinition(
      name: parameter.name,
      type: parameter.type,
      required: true,
      annotations: parameter.annotations,
    );
  }
}
