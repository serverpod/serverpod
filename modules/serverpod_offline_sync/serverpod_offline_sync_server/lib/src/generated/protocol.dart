/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_offline_sync/serverpod_offline_sync.dart'
    as _icw2tu00;
import 'business/commit_hint.dart' as _iyifep2s;
export 'business/commit_hint.dart';
export 'package:serverpod_offline_sync/serverpod_offline_sync.dart'
    hide Protocol;

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  final Set<_is.SerializationManager> _hostProtocols = {};

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_iyifep2s.OfflineSyncCommitHint>,
          _is.getType<_iyifep2s.OfflineSyncCommitHint?>,
          _is.getType<Map<_is.UuidValue, int>>,
          _is.getType<_icw2tu00.Hlc>,
          _is.getType<_icw2tu00.Hlc?>,
        ],
        modules: const [
          _icw2tu00.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Hlc',
          'OfflineSyncCommitHint',
        ],
        classNamePrefix: 'serverpod_offline_sync.',
      );

  static List<_isp.TableDefinition> get targetTableDefinitions =>
      _ownTableDefinitions;

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    ..._icw2tu00.Protocol() is _is.DatabaseSerializationManager
        ? (_icw2tu00.Protocol() as _is.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
  ];

  void registerHostProtocol(
    String projectName,
    _is.SerializationManager protocol,
  ) {
    _hostProtocols.add(protocol);
    _icw2tu00.Protocol().registerHostProtocol(projectName, protocol);
  }

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.normalizeClassName(
        _is.ProtocolDeserialization.readClassName(data),
        prefix: 'serverpod_offline_sync.',
      );

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = _is.ProtocolDeserialization.normalizeClassName(
      rawDataClassName,
      prefix: 'serverpod_offline_sync.',
    );
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iyifep2s.OfflineSyncCommitHint) {
      return _iyifep2s.OfflineSyncCommitHint.fromJson(data) as T;
    }
    if (t == _is.getType<_iyifep2s.OfflineSyncCommitHint?>()) {
      return (data != null
              ? _iyifep2s.OfflineSyncCommitHint.fromJson(data)
              : null)
          as T;
    }
    if (t == Map<_is.UuidValue, int>) {
      return Map.fromEntries(
            (data as List).map(
              (e) => MapEntry(
                deserialize<_is.UuidValue>(e['k']),
                deserialize<int>(e['v']),
              ),
            ),
          )
          as T;
    }
    if (t == _icw2tu00.Hlc) {
      return _icw2tu00.Hlc.fromJson(data) as T;
    }
    if (t == _is.getType<_icw2tu00.Hlc?>()) {
      return (data != null ? _icw2tu00.Hlc.fromJson(data) : null) as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _icw2tu00.Hlc => 'Hlc',
      _iyifep2s.OfflineSyncCommitHint => 'OfflineSyncCommitHint',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'serverpod_offline_sync.',
        '',
      );
    }

    switch (data) {
      case _icw2tu00.Hlc():
        return 'Hlc';
      case _iyifep2s.OfflineSyncCommitHint():
        return 'OfflineSyncCommitHint';
    }
    className = _icw2tu00.Protocol().getClassNameForObject(data);
    if (className != null) return className;
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Hlc') {
      return deserialize<_icw2tu00.Hlc>(data['data']);
    }
    if (dataClassName == 'OfflineSyncCommitHint') {
      return deserialize<_iyifep2s.OfflineSyncCommitHint>(data['data']);
    }
    try {
      return _icw2tu00.Protocol().deserializeByClassName(data);
    } on _is.DeserializationClassNameNotFoundException catch (_) {}
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  @override
  Object? dynamicFieldToJson(
    Object? object, {
    bool forProtocol = false,
  }) {
    if ((object is List || object is Set || object is Map) ||
        getClassNameForObject(object) != null) {
      return super.dynamicFieldToJson(object, forProtocol: forProtocol);
    }
    for (final protocol in _hostProtocols) {
      final className = protocol.getClassNameForObject(object);
      if (className == null) continue;
      final host = protocol.getModuleName();
      final wrapped = {
        'className': className.contains('.') ? className : '$host.$className',
        'data': object,
      };
      return forProtocol
          ? _is.SerializationManager.toEncodableForProtocol(wrapped)
          : _is.SerializationManager.toEncodable(wrapped);
    }
    return super.dynamicFieldToJson(object, forProtocol: forProtocol);
  }

  @override
  dynamic deserializeDynamicFieldValue(Object? value) {
    if (value == null) return null;
    if (value is! Map<String, dynamic> || value['className'] is! String) {
      throw FormatException(
        'Dynamic fields are encoded as a Map with className and data, but got '
        '${value.runtimeType} instead.',
      );
    }
    final className = value['className'] as String;
    for (final protocol in _hostProtocols) {
      final host = protocol.getModuleName();
      final hostPrefix = '$host.';
      if (className.startsWith(hostPrefix)) {
        final strippedClassName = className.substring(hostPrefix.length);
        if (strippedClassName.contains('.')) {
          throw FormatException(
            'Dynamic field className must not use multiple prefixes: $className',
          );
        }
        final hostData = Map<String, dynamic>.from(value);
        hostData['className'] = strippedClassName;
        return protocol.deserializeByClassName(hostData);
      }
    }
    if (className.contains('.')) {
      for (final protocol in _hostProtocols) {
        try {
          return protocol.deserializeByClassName(value);
        } on _is.DeserializationClassNameNotFoundException catch (_) {}
      }
    }
    return deserializeByClassName(value);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var protocol = _icw2tu00.Protocol();
      var table = protocol is _is.DatabaseSerializationManager
          ? (protocol as _is.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'serverpod_offline_sync';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
