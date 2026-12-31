import 'package:serverpod_cli/analyzer.dart';
import 'package:serverpod_cli/src/analyzer/code_analysis_collector.dart';
import 'package:serverpod_cli/src/analyzer/models/checker/analyze_checker.dart';
import 'package:serverpod_cli/src/analyzer/models/converter/converter.dart';
import 'package:serverpod_cli/src/analyzer/models/definitions.dart';
import 'package:serverpod_cli/src/analyzer/models/utils/model_relation_utils.dart';
import 'package:serverpod_cli/src/analyzer/models/validation/keywords.dart';
import 'package:serverpod_cli/src/analyzer/models/validation/restrictions/base.dart';
import 'package:serverpod_cli/src/analyzer/models/validation/restrictions/default.dart';
import 'package:serverpod_cli/src/analyzer/models/validation/restrictions/scope.dart';
import 'package:serverpod_cli/src/analyzer/models/validation/restrictions/sync.dart';
import 'package:serverpod_cli/src/util/model_helper.dart';
import 'package:serverpod_cli/src/util/string_validators.dart';
import 'package:serverpod_cli/src/util/type_validators.dart';
import 'package:serverpod_service_client/serverpod_service_client.dart';
import 'package:serverpod_shared/serverpod_shared.dart';
import 'package:source_span/source_span.dart';
import 'package:yaml/yaml.dart';

import 'model_relations.dart';

const _globallyRestrictedKeywords = [
  'toJson',
  'toJsonForProtocol',
  'fromJson',
  'toString',
  'hashCode',
  'runtimeType',
  'noSuchMethod',
  'abstract',
  'else',
  'import',
  'super',
  'as',
  'enum',
  'in',
  'switch',
  'assert',
  'export',
  'interface',
  'sync',
  'async',
  'extend',
  'is',
  'this',
  'await',
  'extension',
  'library',
  'throw',
  'break',
  'external',
  'mixin',
  'true',
  'case',
  'factory',
  'new',
  'try',
  'class',
  'final',
  'catch',
  'false',
  'null',
  'typedef',
  'on',
  'var',
  'const',
  'finally',
  'operator',
  'void',
  'continue',
  'for',
  'part',
  'while',
  'covariant',
  'function',
  'rethrow',
  'with',
  'default',
  'get',
  'return',
  'yield',
  'deferred',
  'hide',
  'set',
  'do',
  'if',
  'show',
  'dynamic',
  'implements',
  'static',
];

const _databaseModelReservedFieldNames = [
  'count',
  'insert',
  'update',
  'deleteRow',
  'delete',
  'findById',
  'findSingleRow',
  'find',
  'setColumn',
  'toJsonForDatabase',
  'tableName',
  'include',
  'db',
  'table',
];

/// We reserve 7 characters to enable deterministic generation of the following
/// suffixes:
/// - "_id_seq" suffix for the default value for serial id fields stored in the
/// server generated table definition.
/// - "_fk_{index}" suffix for foreign key constraints.
const _reservedTableSuffixChars = 7;

/// We reserve 2 characters to enable implicit foreign key field generation
/// without truncation since we append "id" as a suffix of on the field name.
const _reservedColumnSuffixChars = 2;

const _maxTableNameLength =
    DatabaseConstants.pgsqlMaxNameLimitation - _reservedTableSuffixChars;
const _maxColumnNameLength =
    DatabaseConstants.pgsqlMaxNameLimitation - _reservedColumnSuffixChars;

class Restrictions {
  final GeneratorConfig config;
  String documentType;
  YamlMap documentContents;
  SerializableModelDefinition? documentDefinition;
  ParsedModelsCollection parsedModels;

  Restrictions({
    required this.config,
    required this.documentType,
    required this.documentContents,
    this.documentDefinition,
    required this.parsedModels,
  });

  List<SourceSpanSeverityException> validateClassName(
    String parentNodeName,
    dynamic className,
    SourceSpan? span,
  ) {
    if (className is! String) {
      return [
        SourceSpanSeverityException(
          'The "$documentType" type must be a String.',
          span,
        ),
      ];
    }

    if (!StringValidators.isValidClassName(className)) {
      return [
        SourceSpanSeverityException(
          'The "$documentType" type must be a valid class name (e.g. PascalCaseString).',
          span,
        ),
      ];
    }

    const reservedClassNames = {
      'List',
      'Set',
      'Map',
      'String',
      'DateTime',
      'Client',
      'Endpoints',
      'Protocol',
      'Vector',
      'HalfVector',
      'SparseVector',
      'Bit',
      '_Record',
    };
    if (reservedClassNames.contains(className)) {
      return [
        SourceSpanSeverityException(
          'The class name "$className" is reserved and cannot be used.',
          span,
        ),
      ];
    }

    var duplicateExtraClass = config.extraClasses
        .cast<TypeDefinition?>()
        .firstWhere(
          (extraClass) => extraClass?.className == className,
          orElse: () => null,
        );

    if (duplicateExtraClass != null) {
      return [
        SourceSpanSeverityException(
          'The $documentType name "$className" is already used by a custom class (${duplicateExtraClass.url}).',
          span,
        ),
      ];
    }

    var classesByName = parsedModels.classNames[className]?.where(
      (model) => model.type.moduleAlias == documentDefinition?.type.moduleAlias,
    );

    if (classesByName != null && classesByName.length > 1) {
      return [
        SourceSpanSeverityException(
          'The $documentType name "$className" is already used by another model class.',
          span,
        ),
      ];
    }

    if (!(documentDefinition?.isSharedModel ?? false)) {
      var sharedModelWithSameName = parsedModels.classNames[className]
          ?.where((model) => model.isSharedModel)
          .firstOrNull;

      if (sharedModelWithSameName != null) {
        return [
          SourceSpanSeverityException(
            'The $documentType name "$className" is already used by a model in '
            'the shared package "${sharedModelWithSameName.sharedPackageName}". '
            'Server and client models cannot have the same name as shared package models.',
            span,
          ),
        ];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateTableNameKey(
    String parentNodeName,
    String _,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is ModelClassDefinition &&
        definition.isSharedModel &&
        definition.database != ModelDatabaseDefinition.all &&
        definition.database != ModelDatabaseDefinition.sync) {
      return [
        SourceSpanSeverityException(
          'The "table" property in shared packages requires the "database" '
          'property to be set to "all" or "sync".',
          span,
        ),
      ];
    }

    if (!config.isDatabaseEnabled) {
      return [
        SourceSpanSeverityException(
          'The "table" property cannot be used when the database feature is disabled.',
          span,
          severity: SourceSpanSeverity.warning,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateDatabaseKey(
    String parentNodeName,
    String _,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    if (definition.tableName == null) {
      return [
        SourceSpanSeverityException(
          'The "database" property can only be used on classes with a "table" property.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateDatabase(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var database = ModelDatabaseDefinition.values
        .where((e) => e.name == content)
        .firstOrNull;

    if (database == null) {
      return [
        SourceSpanSeverityException(
          'The "database" property must be one of: '
          '${ModelDatabaseDefinition.values.map((e) => e.name).join(', ')}.',
          span,
        ),
      ];
    }

    var definition = documentDefinition;
    if (definition is! ModelClassDefinition ||
        database == ModelDatabaseDefinition.server) {
      return [];
    }

    var errors = <SourceSpanSeverityException>[];

    if (database == ModelDatabaseDefinition.sync) {
      if (!parsedModels.tableNames.containsKey(syncSpacesTableName)) {
        errors.add(SourceSpanSeverityException(syncModuleMissingError, span));
      }
    }

    var invalidScopedFields = definition.fieldsIncludingInherited.where(
      (field) =>
          field.shouldPersist &&
          field.scope == ModelFieldScopeDefinition.serverOnly &&
          field.name != defaultPrimaryKeyName,
    );

    for (var field in invalidScopedFields) {
      errors.add(
        SourceSpanSeverityException(
          'The field "${field.name}" must use scope "all" when the class has '
          '"database: ${database.name}".',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateTable(
    String parentNodeName,
    dynamic tableName,
    SourceSpan? span,
  ) {
    return [
      ..._validateTableName(tableName, span),
      ..._validateTableInheritedIdField(span),
      if (tableName is String)
        ..._validateTableInheritedIndexes(tableName, span),
    ];
  }

  List<SourceSpanSeverityException> _validateTableName(
    dynamic tableName,
    SourceSpan? span,
  ) {
    if (tableName is! String) {
      return [
        SourceSpanSeverityException(
          'The "table" property must be a snake_case_string.',
          span,
        ),
      ];
    }

    if (!StringValidators.isValidTableName(tableName)) {
      return [
        SourceSpanSeverityException(
          'The "table" property must be a snake_case_string.',
          span,
        ),
      ];
    }

    if (!parsedModels.isTableNameUnique(documentDefinition, tableName)) {
      var otherClass = parsedModels.findByTableName(
        tableName,
        ignore: documentDefinition,
      );

      return [
        SourceSpanSeverityException(
          'The table name "$tableName" is already in use by the class "${otherClass?.className}".',
          span,
        ),
      ];
    }

    if (tableName.length > _maxTableNameLength) {
      return [
        SourceSpanSeverityException(
          'The table name "$tableName" exceeds the $_maxTableNameLength character table name limitation.',
          span,
        ),
      ];
    }

    var currentModel = parsedModels.findByTableName(tableName);

    if (currentModel is ModelClassDefinition) {
      var ancestorWithTable = _findTableClassInParentClasses(currentModel);

      if (ancestorWithTable != null) {
        return [
          SourceSpanSeverityException(
            'The "table" property is not allowed because another class, "${ancestorWithTable.className}", in the class hierarchy already has one defined. Only one table definition is allowed when using inheritance.',
            span,
          ),
        ];
      }
    }
    return [];
  }

  List<SourceSpanSeverityException> validateServerOnlyKey(
    String parentNodeName,
    String _,
    SourceSpan? span,
  ) {
    if (documentDefinition?.isSharedModel ?? false) {
      return [
        SourceSpanSeverityException(
          'The "serverOnly" property is not allowed in shared packages.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateExtendingClassName(
    String parentNodeName,
    dynamic parentClassName,
    SourceSpan? span,
  ) {
    if (parentClassName is! String) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.extendsClass} type must be a String.',
          span,
        ),
      ];
    }

    var parentClass = parsedModels.findByClassName(parentClassName);

    if (parentClass == null) {
      return [
        SourceSpanSeverityException(
          'The class "$parentClassName" was not found in any model.',
          span,
        ),
      ];
    }

    if (parentClass.type.moduleAlias != defaultModuleAlias &&
        !parentClass.isSharedModel) {
      return [
        SourceSpanSeverityException(
          'You can only extend classes from your own project.',
          span,
        ),
      ];
    }

    if (parentClass.type.moduleAlias != documentDefinition?.type.moduleAlias &&
        parentClass is ClassDefinition &&
        parentClass.isSealed) {
      return [
        SourceSpanSeverityException(
          'Cannot extend a sealed ${parentClass.typeName} class from another package.',
          span,
        ),
      ];
    }

    var currentModel = parsedModels.findByClassName(
      documentDefinition!.className,
    );

    if (currentModel is ClassDefinition) {
      if (currentModel.runtimeType != parentClass.runtimeType) {
        final currentTypeName = currentModel.typeName;
        final parentTypeName = parentClass is ClassDefinition
            ? parentClass.typeName
            : parentClass.runtimeType.toString();
        return [
          SourceSpanSeverityException(
            'A $currentTypeName class can only extend another $currentTypeName '
            'class, but got parent $parentTypeName class "${parentClass.className}".',
            span,
          ),
        ];
      }

      var ancestorServerOnlyClass = _findServerOnlyClassInParentClasses(
        currentModel,
      );

      if (!documentDefinition!.serverOnly && ancestorServerOnlyClass != null) {
        return [
          SourceSpanSeverityException(
            'Cannot extend a "serverOnly" class in the inheritance chain ("${ancestorServerOnlyClass.className}") unless class is marked as "serverOnly".',
            span,
          ),
        ];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateParentKey(
    String parentNodeName,
    String _,
    SourceSpan? span,
  ) {
    var errors = <SourceSpanSeverityException>[];
    var definition = documentDefinition;

    if (definition is! ClassDefinition) return errors;

    var field = definition.findField(parentNodeName);
    if (field == null) return errors;

    if (!field.type.isIdType) {
      errors.add(
        SourceSpanSeverityException(
          'The "parent" property should be omitted on model relations.',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateDatabaseActionKey(
    String parentNodeName,
    String key,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var field = definition.findField(parentNodeName);
    if (field == null) return [];

    if (field.relation?.isForeignKeyOrigin == false) {
      return [
        SourceSpanSeverityException(
          'The "$key" property can only be set on the side holding the foreign key.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateDeferrableValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var booleanErrors = BooleanValueRestriction().validate(
      parentNodeName,
      content,
      span,
    );
    if (booleanErrors.isNotEmpty) return booleanErrors;

    // A deferrable constraint is still checked immediately by default, which
    // does not satisfy the deferred requirement of synced tables.
    if (_requiresSyncDeferredRelation(parentNodeName)) {
      return [SourceSpanSeverityException(syncRelationDeferredError, span)];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateDeferredValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var booleanErrors = BooleanValueRestriction().validate(
      parentNodeName,
      content,
      span,
    );
    if (booleanErrors.isNotEmpty) return booleanErrors;

    if (!_isYamlTrue(content) &&
        _requiresSyncDeferredRelation(parentNodeName)) {
      return [SourceSpanSeverityException(syncRelationDeferredError, span)];
    }

    return [];
  }

  bool _requiresSyncDeferredRelation(String fieldName) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition || !definition.isSyncTable) {
      return false;
    }

    var field = definition.findField(fieldName);
    if (field == null) return false;

    return requiresSyncDeferredRelation(definition, field);
  }

  List<SourceSpanSeverityException> validateOptionalKey(
    String parentNodeName,
    String _,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;

    if (definition is! ClassDefinition) return [];

    var field = definition.findField(parentNodeName);
    if (field == null) return [];

    if (field.type.isIdType) {
      return [
        SourceSpanSeverityException(
          'The "optional" property should be omitted on id fields.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateOptionalValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var booleanErrors = BooleanValueRestriction().validate(
      parentNodeName,
      content,
      span,
    );
    if (booleanErrors.isNotEmpty) return booleanErrors;

    if (!_isYamlTrue(content)) return [];

    var definition = documentDefinition;
    if (definition is! ClassDefinition) return [];

    var field = definition.findField(parentNodeName);
    if (field == null) return [];

    // Only the side holding the foreign key can be validated. On the other
    // side the referenced field is the local primary key, which says nothing
    // about the nullability of the relation.
    var relation = field.relation;
    if (relation == null || !relation.isForeignKeyOrigin) return [];

    var foreignKeyFieldName = _relationForeignKeyFieldName(relation);
    if (foreignKeyFieldName == null) return [];

    var foreignKeyField = definition.findField(foreignKeyFieldName);
    if (foreignKeyField != null && !foreignKeyField.type.nullable) {
      return [
        SourceSpanSeverityException(
          'An optional relation requires the foreign key field "$foreignKeyFieldName" to be nullable.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateTableIndexName(
    String parentNodeName,
    String indexName,
    SourceSpan? span,
  ) {
    if (!StringValidators.isValidTableIndexName(indexName)) {
      return [
        SourceSpanSeverityException(
          'Invalid format for index "$indexName", must follow the format lower_snake_case.',
          span,
        ),
      ];
    }

    var definition = documentDefinition;
    if (definition is ModelClassDefinition && definition.tableName != null) {
      if (indexName == definition.tableName) {
        return [
          SourceSpanSeverityException(
            'The index name "$indexName" cannot be the same as the table name. Use a unique name for the index.',
            span,
          ),
        ];
      }

      var reservedIndex = parsedModels.findAutoUniqueIndexOwner(indexName);
      if (reservedIndex != null) {
        return [
          SourceSpanSeverityException(
            'The index name "$indexName" is reserved for the field '
            '"${reservedIndex.field.name}" of the model '
            '"${reservedIndex.model.className}" marked as unique '
            '(auto-generated). Either remove the unique modifier from the '
            'field or use a different name for this index.',
            span,
          ),
        ];
      }

      if (!parsedModels.isIndexNameUnique(documentDefinition, indexName)) {
        var collision = parsedModels.findByIndexName(
          indexName,
          ignore: documentDefinition,
        );

        return [
          SourceSpanSeverityException(
            'The index name "$indexName" is already used by the model class "${collision?.className}".',
            span,
          ),
        ];
      }

      if (indexName.length > DatabaseConstants.pgsqlMaxNameLimitation) {
        final baseMessage =
            'The index name "$indexName" exceeds the ${DatabaseConstants.pgsqlMaxNameLimitation} character index name limitation.';

        if (definition.inheritedIndexes.any((i) => i.name == indexName)) {
          return [
            SourceSpanSeverityException(
              '$baseMessage '
              'Consider shortening either the base index name or the table name. '
              'Note that changing the base index name may require dropping and '
              'recreating indexes for other tables that already extend the '
              'model where it is defined.',
              span,
            ),
          ];
        }

        return [
          SourceSpanSeverityException(baseMessage, span),
        ];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateFieldName(
    String parentNodeName,
    String fieldName,
    SourceSpan? span,
  ) {
    if (StringValidators.isInvalidFieldValueInfoSeverity(fieldName)) {
      return [
        SourceSpanSeverityException(
          'Field names should be valid Dart variable names (e.g. camelCaseString).',
          span,
          severity: SourceSpanSeverity.info,
        ),
      ];
    }

    if (!StringValidators.isValidFieldName(fieldName)) {
      return [
        SourceSpanSeverityException(
          'Field names must be valid Dart variable names (e.g. camelCaseString).',
          span,
        ),
      ];
    }

    var def = documentDefinition;
    if (def is ModelClassDefinition && def.tableName != null) {
      if (_databaseModelReservedFieldNames.contains(fieldName)) {
        return [
          SourceSpanSeverityException(
            'The field name "$fieldName" is reserved and cannot be used.',
            span,
          ),
        ];
      }

      if (def.isSyncTable && fieldName == syncSpaceIdFieldName) {
        var field = def.findField(fieldName);
        var syncError = field == null
            ? null
            : validateSyncSpaceIdFieldRelation(field);
        if (syncError != null) {
          return [SourceSpanSeverityException(syncError, span)];
        }
      }
    }

    if (_globallyRestrictedKeywords.contains(fieldName)) {
      return [
        SourceSpanSeverityException(
          'The field name "$fieldName" is reserved and cannot be used.',
          span,
        ),
      ];
    }

    if (fieldName.length > _maxColumnNameLength) {
      return [
        SourceSpanSeverityException(
          'The field name "$fieldName" exceeds the $_maxColumnNameLength character field name limitation.',
          span,
        ),
      ];
    }

    if (def is ClassDefinition) {
      var currentModel = parsedModels.findByClassName(def.className);

      if (currentModel is ClassDefinition) {
        var fieldWithDuplicatedName = _findFieldWithDuplicatedName(
          currentModel,
          fieldName,
        );
        var parentClassWithDuplicatedFieldName =
            _findAncestorWithDuplicatedFieldName(currentModel, fieldName);

        if (fieldWithDuplicatedName != null &&
            parentClassWithDuplicatedFieldName != null) {
          return [
            SourceSpanSeverityException(
              'The field name "$fieldName" is already defined in an inherited class ("${parentClassWithDuplicatedFieldName.className}").',
              span,
            ),
          ];
        }
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateRelationFieldKey(
    String parentNodeName,
    String _,
    SourceSpan? span,
  ) {
    return _validateForeignKeyOwnerProperty(
      parentNodeName,
      span,
      propertyName: Keyword.field,
      removalMessage:
          'remove the specified "${Keyword.field}" reference from one side',
    );
  }

  List<SourceSpanSeverityException> validateRelationFkKey(
    String parentNodeName,
    String _,
    SourceSpan? span,
  ) {
    return _validateForeignKeyOwnerProperty(
      parentNodeName,
      span,
      propertyName: Keyword.fk,
      removalMessage: 'remove the "${Keyword.fk}" property from one side',
    );
  }

  /// Shared validation for the properties that mark the side of a relation
  /// holding the foreign key. Both may only be used on an object relation and
  /// only one side of a relation is allowed to own the key.
  List<SourceSpanSeverityException> _validateForeignKeyOwnerProperty(
    String parentNodeName,
    SourceSpan? span, {
    required String propertyName,
    required String removalMessage,
  }) {
    var classDefinition = documentDefinition;

    if (classDefinition is! ModelClassDefinition) return [];

    var field = classDefinition.findField(parentNodeName);
    if (field == null) return [];

    if (field.type.isListType || field.type.isIdType) {
      return [
        SourceSpanSeverityException(
          'The "$propertyName" property can only be used on an object relation.',
          span,
        ),
      ];
    }

    var foreignFields = parsedModels.findNamedForeignRelationFields(
      classDefinition,
      field,
    );

    if (_isForeignKeyDefinedOnBothSides(field, foreignFields)) {
      return [
        SourceSpanSeverityException(
          'Only one side of the relation is allowed to store the foreign key, '
          '$removalMessage.',
          span,
        ),
      ];
    }

    return [];
  }

  bool _isForeignKeyDefinedOnAnySide(
    SerializableModelFieldDefinition field,
    List<SerializableModelFieldDefinition> foreignFields,
  ) {
    bool isForeignFieldForeignKeyOrigin = _isForeignFieldForeignKeyOrigin(
      foreignFields,
    );

    var isLocalFieldForeignKeyOrigin =
        field.relation?.isForeignKeyOrigin == true;

    return isLocalFieldForeignKeyOrigin || isForeignFieldForeignKeyOrigin;
  }

  bool _isImplicitManyToManyRelation(
    SerializableModelFieldDefinition field,
    SerializableModelFieldDefinition foreignField,
  ) {
    if (!field.type.isListType) return false;
    if (!foreignField.type.isListType) return false;

    return true;
  }

  bool _isForeignKeyDefinedOnBothSides(
    SerializableModelFieldDefinition field,
    List<SerializableModelFieldDefinition> foreignFields,
  ) {
    bool isForeignFieldForeignKeyOrigin = _isForeignFieldForeignKeyOrigin(
      foreignFields,
    );

    var isLocalFieldForeignKeyOrigin =
        field.relation?.isForeignKeyOrigin == true;

    return isLocalFieldForeignKeyOrigin && isForeignFieldForeignKeyOrigin;
  }

  bool _isForeignFieldForeignKeyOrigin(
    List<SerializableModelFieldDefinition> foreignFields,
  ) {
    var isForeignFieldForeignKeyOrigin = foreignFields.any(
      (element) => element.relation?.isForeignKeyOrigin == true,
    );
    return isForeignFieldForeignKeyOrigin;
  }

  List<SourceSpanSeverityException> validateRelationFieldName(
    String parentNodeName,
    dynamic fieldName,
    SourceSpan? span,
  ) {
    if (fieldName is! String) return [];

    var classDefinition = documentDefinition;
    if (classDefinition is! ModelClassDefinition) return [];

    var foreignKeyField = classDefinition.findField(fieldName);
    if (foreignKeyField == null) {
      return [
        SourceSpanSeverityException(
          'The field "$fieldName" was not found in the class.',
          span,
        ),
      ];
    }

    if (!foreignKeyField.shouldPersist) {
      return [
        SourceSpanSeverityException(
          'The field "$fieldName" is not persisted and cannot be used in a relation.',
          span,
        ),
      ];
    }

    var foreignKeyRelation = foreignKeyField.relation;
    if (foreignKeyRelation is! ForeignRelationDefinition) return [];

    var field = classDefinition.findField(parentNodeName);
    var relation = field?.relation;
    if (relation is UnresolvableObjectRelationDefinition &&
        relation.reason == UnresolvableReason.relationAlreadyDefinedForField) {
      return [
        SourceSpanSeverityException(
          'The field "${foreignKeyField.name}" already has a relation and cannot be used as relation field.',
          span,
        ),
      ];
    }

    var parentClasses = parsedModels.tableNames[foreignKeyRelation.parentTable];

    if (parentClasses == null || parentClasses.isEmpty) return [];

    var parentClass = parentClasses.first;
    if (parentClass is! ClassDefinition) return [];

    var referenceField = parentClass.findField(
      foreignKeyRelation.foreignFieldName,
    );

    if (foreignKeyField.type.className != referenceField?.type.className) {
      return [
        SourceSpanSeverityException(
          'The field "$fieldName" is of type "${foreignKeyField.type.className}" but reference field "${foreignKeyRelation.foreignFieldName}" is of type "${referenceField?.type.className}".',
          span,
        ),
      ];
    }

    var isLocalFieldForeignKeyOrigin =
        field?.relation?.isForeignKeyOrigin == true;

    if (isLocalFieldForeignKeyOrigin &&
        _isOneToOneObjectRelation(field, classDefinition) &&
        !_hasUniqueFieldIndex(foreignKeyField)) {
      return [
        SourceSpanSeverityException(
          'The field "${foreignKeyField.name}" does not have a unique index which is required to be used in a one-to-one relation.',
          span,
        ),
      ];
    }

    return [];
  }

  bool _isOneToOneObjectRelation(
    SerializableModelFieldDefinition? field,
    ModelClassDefinition classDefinition,
  ) {
    if (field == null) return false;

    if (field.type.isListType) return false;

    var foreignFields = parsedModels.findNamedForeignRelationFields(
      classDefinition,
      field,
    );

    if (foreignFields.isEmpty) return false;
    if (foreignFields.any((element) => element.type.isListType)) return false;

    return true;
  }

  bool _hasUniqueFieldIndex(
    SerializableModelFieldDefinition? field,
  ) {
    if (field == null) return false;

    var fieldIndexesWithUnique = field.indexes.where((index) => index.unique);

    return fieldIndexesWithUnique.any((index) => index.fields.length == 1);
  }

  List<SourceSpanSeverityException> validateIndexUniqueKey(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var index = definition.indexes.firstWhere(
      (index) => index.name == parentNodeName,
    );

    if (index.isVectorIndex) {
      return [
        SourceSpanSeverityException(
          'The "unique" property cannot be used with vector indexes of '
          'type "${index.type}".',
          span,
        ),
      ];
    }

    if (definition.isSyncTable) {
      var syncError = validateSyncUniqueIndex(definition, index, parsedModels);
      if (syncError != null) {
        return [SourceSpanSeverityException(syncError, span)];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateIndexNullsDistinctKey(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var index = definition.indexes.firstWhere(
      (index) => index.name == parentNodeName,
    );

    if (!index.unique) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.nullsDistinct}" property can only be used with unique indexes.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateIndexOperatorClassKey(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var index = definition.indexes.firstWhere(
      (index) => index.name == parentNodeName,
    );

    if (!index.isGinIndex) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.operatorClass}" property can only be used with gin indexes.',
          span,
        ),
      ];
    }

    if (index.ginOperatorClass == GinOperatorClass.trgmOps) {
      var nonStringFields = definition.fieldsIncludingInherited
          .where(
            (field) =>
                index.fields.contains(field.columnName) &&
                field.type.className != 'String',
          )
          .map((field) => field.name)
          .toList();
      if (nonStringFields.isNotEmpty) {
        return [
          SourceSpanSeverityException(
            'The "gin" index type with operator class "trgmOps" requires all '
            'indexed fields to be of type String (fields: ${nonStringFields.join(', ')}).',
            span,
          ),
        ];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateIndexDistanceFunctionKey(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var index = definition.indexes.firstWhere(
      (index) => index.name == parentNodeName,
    );

    if (!index.isVectorIndex) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.distanceFunction}" property can only be used with vector '
          'indexes of type "${VectorIndexType.values.map((e) => e.name).join(", ")}".',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateIndexParametersKey(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var index = definition.indexes.firstWhere(
      (index) => index.name == parentNodeName,
    );

    if (!index.isVectorIndex) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.parameters}" property can only be used with vector indexes '
          'of type "${VectorIndexType.values.map((e) => e.name).join(", ")}".',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateRelationInterdependencies(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var classDefinition = documentDefinition;
    if (classDefinition is! ClassDefinition) return const [];

    var field = classDefinition.findField(parentNodeName);
    if (field == null) return const [];

    if (field.type.isIdType && !AnalyzeChecker.isParentDefined(content)) {
      return [
        SourceSpanSeverityException(
          'The "parent" property must be defined on id fields.',
          span,
        ),
      ];
    }

    if (classDefinition is ModelClassDefinition &&
        classDefinition.isSyncTable) {
      var syncErrors = _validateSyncRelation(
        classDefinition,
        field,
        content,
        span,
      );
      if (syncErrors.isNotEmpty) return syncErrors;
    }

    var relation = field.relation;
    if (relation is! ObjectRelationDefinition) return const [];

    // A non-nullable foreign key that is hidden from the client can never be
    // provided by a client-built object, which makes the model impossible to
    // deserialize on the server. Declaring the foreign key field with a scope
    // that reaches the client is what makes the non-optional relation usable,
    // not the mere presence of the "field" property.
    var foreignKeyField = classDefinition.findField(relation.fieldName);
    var isForeignKeyVisibleToClient =
        foreignKeyField != null &&
        foreignKeyField.scope != ModelFieldScopeDefinition.serverOnly;

    if (!isForeignKeyVisibleToClient &&
        !classDefinition.serverOnly &&
        field.scope == ModelFieldScopeDefinition.serverOnly &&
        !relation.nullableRelation) {
      return [
        SourceSpanSeverityException(
          'The relation with scope "${field.scope.name}" requires the relation to be optional.',
          span,
        ),
      ];
    }

    return const [];
  }

  List<SourceSpanSeverityException> validateParentName(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    if (content == null) return [];

    if (content is! String) {
      return [
        SourceSpanSeverityException(
          'The "parent" value must be a String.',
          span,
        ),
      ];
    }

    var definition = documentDefinition;
    if (definition is ModelClassDefinition && definition.tableName == null) {
      return [
        SourceSpanSeverityException(
          'The "table" property must be defined in the class to set a parent on a field.',
          span,
        ),
      ];
    }

    if (!StringValidators.isValidTableIndexName(content)) {
      return [
        SourceSpanSeverityException(
          'The parent must reference a valid table name (e.g. parent=table_name). "$content" is not a valid parent name.',
          span,
        ),
      ];
    }

    if (!parsedModels.tableNames.containsKey(content)) {
      return [
        SourceSpanSeverityException(
          'The parent table "$content" was not found in any model.',
          span,
        ),
      ];
    }

    if (definition is! ModelClassDefinition) return [];

    if (parentNodeName == syncSpaceIdFieldName) {
      var syncError = validateSyncSpaceIdParentTable(content);
      if (syncError != null) {
        return [SourceSpanSeverityException(syncError, span)];
      }
    }

    var parentDefinition = parsedModels.findByTableName(content);
    if (parentDefinition is ModelClassDefinition) {
      var foreignKeyField = definition.findField(parentNodeName);
      var referenceField = parentDefinition.findField(defaultPrimaryKeyName);
      if (foreignKeyField != null &&
          foreignKeyField.type.isIdType &&
          referenceField != null &&
          foreignKeyField.type.className != referenceField.type.className) {
        return [
          SourceSpanSeverityException(
            'The field "$parentNodeName" is of type '
            '"${foreignKeyField.type.className}" but reference field "id" '
            'on table "$content" is of type "${referenceField.type.className}".',
            span,
          ),
        ];
      }

      var syncBoundaryError = validateSyncRelationBoundary(
        model: definition,
        relatedModel: parentDefinition,
        foreignKeyField: definition.findField(parentNodeName),
      );
      if (syncBoundaryError != null) {
        return [SourceSpanSeverityException(syncBoundaryError, span)];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateFieldType(
    String parentNodeName,
    dynamic type,
    SourceSpan? span,
  ) {
    if (type is! String) {
      return [
        SourceSpanSeverityException(
          'The field must have a datatype defined (e.g. field: String).',
          span,
        ),
      ];
    }

    var errors = <SourceSpanSeverityException>[];

    var classDefinition = documentDefinition;
    if (classDefinition is! ClassDefinition) return errors;

    var field = classDefinition.findField(parentNodeName);
    if (field == null) return errors;

    if (classDefinition.isSharedModel &&
        classDefinition.fields.any(
          (field) => field.scope == ModelFieldScopeDefinition.serverOnly,
        )) {
      errors.add(
        SourceSpanSeverityException(
          'Field "$parentNodeName" is part of a shared model and can not have '
          'scope defined to "serverOnly". To create a server only field, define '
          'a subclass of the shared model on the server project and set the '
          'field to "serverOnly" in the subclass.',
          span,
        ),
      );
    }

    errors.addAll(_validateFieldDataType(field.type, span));
    errors.addAll(_validateIdFieldDataType(field, span));
    errors.addAll(_validateSyncSpaceIdFieldType(field, span));

    // Abort further validation if the field data type has errors.
    if (errors.isNotEmpty) return errors;

    var fieldClassDefinitions = _extractAllClassDefinitionsFromType(field.type);
    for (var classDefinition in fieldClassDefinitions) {
      if (classDefinition.serverOnly &&
          !ScopeValueRestriction.serverOnlyClassAllowedScopes.contains(
            field.scope,
          )) {
        errors.add(
          SourceSpanSeverityException(
            'The type "${classDefinition.className}" is a server only class and can only be used fields with scope ${ScopeValueRestriction.serverOnlyClassAllowedScopes.map((e) => e.name)} (e.g $parentNodeName: ${classDefinition.className}, scope=${ScopeValueRestriction.serverOnlyClassAllowedScopes.first.name}).',
            span?.subspan(
              span.text.indexOf(classDefinition.className),
              span.text.indexOf(classDefinition.className) +
                  classDefinition.className.length,
            ),
          ),
        );
      }
    }

    if (field.isSymbolicRelation) {
      errors.addAll(
        _validateFieldRelationType(
          parentNodeName: parentNodeName,
          type: type,
          field: field,
          span: span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateColumnName(
    String parentNodeName,
    dynamic column,
    SourceSpan? span,
  ) {
    if (column is! String) return [];

    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    if ((parentNodeName == defaultPrimaryKeyName)) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.columnKey}" key is not allowed on the "id" field.',
          span,
        ),
      ];
    }

    if (definition.isSyncTable && parentNodeName == syncSpaceIdFieldName) {
      return [SourceSpanSeverityException(syncSpaceIdColumnNameError, span)];
    }

    if (column.length > _maxColumnNameLength) {
      return [
        SourceSpanSeverityException(
          'The column name "$column" exceeds the $_maxColumnNameLength '
          'character column name limitation.',
          span,
        ),
      ];
    }

    var currentModel = parsedModels.findByClassName(definition.className);

    if (currentModel is ModelClassDefinition) {
      final fieldsWithColumn = _findFieldsWithColumn(currentModel, column);

      if (fieldsWithColumn.length > 1) {
        return [
          SourceSpanSeverityException(
            'The column "$column" should only be used for a single field.',
            span,
          ),
        ];
      }

      final [field] = fieldsWithColumn;
      if (field.isSymbolicRelation) {
        return [
          SourceSpanSeverityException(
            'The "${Keyword.columnKey}" key is only allowed on a '
            'foreign key relation field.',
            span,
          ),
        ];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> validateJsonKey(
    String parentNodeName,
    dynamic jsonKey,
    SourceSpan? span,
  ) {
    if (jsonKey is! String) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.jsonKey}" value must be a String.',
          span,
        ),
      ];
    }

    if (jsonKey.isEmpty) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.jsonKey}" value cannot be empty.',
          span,
        ),
      ];
    }

    var definition = documentDefinition;
    if (definition == null) return [];

    var currentModel = parsedModels.findByClassName(definition.className);

    if (currentModel is ClassDefinition) {
      final fieldsWithJsonKey = _findFieldsWithJsonKey(currentModel, jsonKey);

      if (fieldsWithJsonKey.length > 1) {
        return [
          SourceSpanSeverityException(
            'The jsonKey "$jsonKey" is used by multiple fields. Each field must have a unique JSON key.',
            span,
          ),
        ];
      }
    }

    return [];
  }

  List<SourceSpanSeverityException> _validateTableInheritedIdField(
    SourceSpan? span,
  ) {
    final model = documentDefinition;
    if (model is! ModelClassDefinition || !model.isIdInherited) return [];

    var errors = _validateIdFieldDataType(model.idField, span);

    if (model.idField.defaultModelValue != null) {
      var defaultModelErrors = DefaultValueRestriction(
        Keyword.defaultKey,
        documentDefinition,
      ).validate(model.idField.name, model.idField.defaultModelValue, span);
      errors.addAll(defaultModelErrors);
    }

    if (model.idField.defaultPersistValue != null) {
      var defaultPersistErrors = DefaultValueRestriction(
        Keyword.defaultKey,
        documentDefinition,
      ).validate(model.idField.name, model.idField.defaultPersistValue, span);
      errors.addAll(defaultPersistErrors);
    }

    errors = [
      for (var error in errors)
        SourceSpanSeverityException(
          error.severity == SourceSpanSeverity.error
              ? 'The "table" property is not allowed due to invalid "id" field '
                    'defined on parent classes. ${error.message}'
              : 'The inherited "id" field: ${error.message}',
          error.span,
          severity: error.severity,
        ),
    ];

    if (model.idField.scope != ModelFieldScopeDefinition.all &&
        !(model.serverOnly &&
            model.idField.scope == ModelFieldScopeDefinition.serverOnly)) {
      errors.add(
        SourceSpanSeverityException(
          'The "table" property is not allowed when parent classes set the '
          '${Keyword.scope} of the "id" field to a value other than "all".',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> _validateTableInheritedIndexes(
    String tableName,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var indexNames = definition.inheritedIndexes.map((i) => i.name);
    final errors = [
      for (var indexName in indexNames)
        ...validateTableIndexName(tableName, indexName, span),
    ];

    if (definition.isSyncTable) {
      errors.addAll([
        for (var index in definition.inheritedIndexes)
          if (validateSyncUniqueIndex(definition, index, parsedModels)
              case var syncError?)
            SourceSpanSeverityException(syncError, span),
      ]);
    }

    return errors;
  }

  List<SourceSpanSeverityException> _validateIdFieldDataType(
    SerializableModelFieldDefinition field,
    SourceSpan? span,
  ) {
    var classDefinition = documentDefinition;
    if ((classDefinition is! ModelClassDefinition) ||
        (classDefinition.tableName == null) ||
        (field.name != defaultPrimaryKeyName)) {
      return [];
    }

    var errors = <SourceSpanSeverityException>[];

    var typeClassName = field.type.className;
    var supportedTypes = SupportedIdType.all.map((e) => e.type.className);

    if (!supportedTypes.contains(typeClassName)) {
      errors.add(
        SourceSpanSeverityException(
          'The type "$typeClassName" is not a valid id type. Valid options '
          'are: ${supportedTypes.toSet().join(', ')}.',
          span,
        ),
      );
    } else if (!field.hasDefaults && field.type.nullable) {
      var hasGenerator = SupportedIdType.all.any(
        (type) =>
            type.type.className == typeClassName && type.defaultValue != null,
      );
      errors.add(
        SourceSpanSeverityException(
          hasGenerator
              ? 'The type "$typeClassName" must have a default value. Use '
                    'either the "${Keyword.defaultModelKey}" key or the '
                    '"${Keyword.defaultPersistKey}" key to set it.'
              : 'The id type "$typeClassName" has no default generator and '
                    'must be non-nullable. Remove the "?" operator '
                    '(e.g. ${field.name}: $typeClassName).',
          span,
        ),
      );
    } else if (field.defaultPersistValue == defaultIntSerial &&
        !field.type.nullable) {
      errors.add(
        SourceSpanSeverityException(
          'The type "$typeClassName" must be nullable for the field '
          '"${field.name}". Use the "?" operator to make it nullable '
          '(e.g. ${field.name}: $typeClassName?).',
          span,
        ),
      );
    }

    if (classDefinition.isSyncTable && !isSyncIdFieldValid(field)) {
      errors.add(SourceSpanSeverityException(syncIdFieldError, span));
    }

    if (typeClassName == 'DateTime' &&
        (field.defaultModelValue == defaultDateTimeValueNow ||
            field.defaultPersistValue == defaultDateTimeValueNow)) {
      errors.add(
        SourceSpanSeverityException(
          'The "now" default does not guarantee unique IDs. Batched inserts '
          'can collide, and PostgreSQL database defaults reuse the same '
          'timestamp within a transaction. Use distinct caller-supplied timestamps '
          'or change the ID type to UuidValue with a random or random_v7 default.',
          span,
          severity: SourceSpanSeverity.info,
        ),
      );
    }

    return errors;
  }

  /// Validates the type of the `spaceId` field on tables with
  /// `database: sync`.
  List<SourceSpanSeverityException> _validateSyncSpaceIdFieldType(
    SerializableModelFieldDefinition field,
    SourceSpan? span,
  ) {
    var classDefinition = documentDefinition;
    if (classDefinition is! ModelClassDefinition ||
        !classDefinition.isSyncTable ||
        field.name != syncSpaceIdFieldName) {
      return [];
    }

    var syncError = validateSyncSpaceIdFieldType(field);
    if (syncError == null) return [];

    return [SourceSpanSeverityException(syncError, span)];
  }

  List<SourceSpanSeverityException> _validateFieldDataType(
    TypeDefinition fieldType,
    SourceSpan? span,
  ) {
    var typeText = span?.text;
    if (typeText != null && _isNoValidationType(typeText)) return [];

    var errors = <SourceSpanSeverityException>[];

    if (typeText != null &&
        (typeText == 'dynamic?' || typeText.contains('<dynamic?>'))) {
      errors.add(
        SourceSpanSeverityException(
          'The type "$typeText" contains a redundant "?" mark. Remove the "?" '
          'mark to use the type "dynamic" instead, since it is already nullable.',
          span,
        ),
      );
    }

    var moduleAlias = fieldType.moduleAlias;
    if (moduleAlias != null && _isUnresolvedModuleType(fieldType)) {
      errors.add(
        SourceSpanSeverityException(
          'The referenced module "$moduleAlias" is not found.',
          span?.subspan(
            span.text.indexOf(moduleAlias),
            span.text.indexOf(moduleAlias) + moduleAlias.length,
          ),
        ),
      );
      return errors;
    }

    if (!_isValidFieldType(fieldType)) {
      var typeName = fieldType.className;
      errors.add(
        SourceSpanSeverityException(
          'The field has an invalid datatype "$typeName".',
          span?.text.contains(typeName) == true
              ? span?.subspan(
                  span.text.indexOf(typeName),
                  span.text.indexOf(typeName) + typeName.length,
                )
              : span,
        ),
      );
    }

    if (fieldType.isVectorType) {
      if (fieldType.vectorDimension == null) {
        errors.add(
          SourceSpanSeverityException(
            'The vector type must have an integer dimension defined between '
            'parentheses after the type name (e.g. Vector(512)).',
            span,
          ),
        );
      } else if (fieldType.vectorDimension! < 1) {
        errors.add(
          SourceSpanSeverityException(
            'Invalid vector dimension "${fieldType.vectorDimension}". Vector '
            'dimension must be an integer number greater than 0.',
            span,
          ),
        );
      }
    }

    if (fieldType.isMapType) {
      if (fieldType.generics.length == 2) {
        errors.addAll(_validateFieldDataType(fieldType.generics.first, span));
        errors.addAll(_validateFieldDataType(fieldType.generics.last, span));
      } else {
        errors.add(
          SourceSpanSeverityException(
            'The Map type must have two generic types defined (e.g. Map<String, String>).',
            span,
          ),
        );
      }
    } else if (fieldType.isListType) {
      if (fieldType.generics.length == 1) {
        errors.addAll(_validateFieldDataType(fieldType.generics.first, span));
      } else {
        errors.add(
          SourceSpanSeverityException(
            'The List type must have one generic type defined (e.g. List<String>).',
            span,
          ),
        );
      }
    } else if (fieldType.isSetType) {
      if (fieldType.generics.length == 1) {
        errors.addAll(_validateFieldDataType(fieldType.generics.first, span));
      } else {
        errors.add(
          SourceSpanSeverityException(
            'The Set type must have one generic type defined (e.g. Set<String>).',
            span,
          ),
        );
      }
    } else if (fieldType.isRecordType) {
      if (fieldType.generics.isNotEmpty) {
        errors.addAll(
          fieldType.generics.expand(
            (field) => _validateFieldDataType(field, span),
          ),
        );
      } else {
        // The current parser would not create a `Record` type without generics (fields), but we guard against it just in case that ever changes
        errors.add(
          SourceSpanSeverityException(
            'A record type must have at least one field defined (e.g. (int,)).',
            span,
          ),
        );
      }
    } else if (fieldType.generics.isNotEmpty) {
      errors.add(
        SourceSpanSeverityException(
          'The type "${fieldType.className}" cannot have generic types defined.',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> _validateFieldRelationType({
    required String parentNodeName,
    required String type,
    required SerializableModelFieldDefinition field,
    required SourceSpan? span,
  }) {
    String? parsedType = parsedModels.extractReferenceClassName(field);
    var referenceClass = parsedModels.findByClassName(parsedType);

    var errors = <SourceSpanSeverityException>[];
    if (!type.endsWith('?')) {
      errors.add(
        SourceSpanSeverityException(
          'Fields with a model relations must be nullable (e.g. $parentNodeName: $type?).',
          span,
        ),
      );
    }

    if (referenceClass is! ClassDefinition) {
      errors.add(
        SourceSpanSeverityException(
          'Only classes can be used in relations, "$parsedType" is not a class.',
          span,
        ),
      );
    }

    if (referenceClass is ClassDefinition &&
        !_hasTableDefined(referenceClass)) {
      errors.add(
        SourceSpanSeverityException(
          'The class "$parsedType" must have a "table" property defined to be used in a relation.',
          span,
        ),
      );
    }

    var classWithRelation = documentDefinition;
    if (classWithRelation is ModelClassDefinition &&
        classWithRelation.tableName != null &&
        referenceClass is ModelClassDefinition &&
        referenceClass.tableName != null) {
      var className = classWithRelation.className;
      var classDatabase = classWithRelation.database.name;
      var relatedDatabase = referenceClass.database;
      var syncBoundaryError = validateSyncRelationBoundary(
        model: classWithRelation,
        relatedModel: referenceClass,
        foreignKeyField: classWithRelation.foreignKeyField(field),
      );
      if (syncBoundaryError != null) {
        errors.add(SourceSpanSeverityException(syncBoundaryError, span));
      } else if (relatedDatabase != ModelDatabaseDefinition.all &&
          relatedDatabase != classWithRelation.database) {
        errors.add(
          SourceSpanSeverityException(
            'The class "$className" has database "$classDatabase" but the '
            'related class "$parsedType" has database "${relatedDatabase.name}". '
            'Relations can only be defined between tables with the same database '
            'scope. Either use "database: all" or the same "database" for both tables.',
            span,
          ),
        );
      }
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateFieldUniqueValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var errors = _validateFieldUniqueValueFormat(content, span);
    if (errors.isNotEmpty) return errors;

    var definition = documentDefinition;
    if (definition is! ModelClassDefinition || !definition.isSyncTable) {
      return [];
    }

    var field = definition.findField(parentNodeName);
    var index = field?.autoGeneratedUniqueIndexDefinition(
      definition.tableName!,
      definition.fields,
    );
    if (index == null) return [];

    var syncError = validateSyncUniqueIndex(definition, index, parsedModels);
    if (syncError == null) return [];

    return [SourceSpanSeverityException(syncError, span)];
  }

  List<SourceSpanSeverityException> _validateFieldUniqueValueFormat(
    dynamic content,
    SourceSpan? span,
  ) {
    if (content is bool) return [];

    if (content is String) {
      if (content.toLowerCase() == 'true') return [];
      if (content.toLowerCase() == 'false') {
        return [
          SourceSpanSeverityException(
            'The "${Keyword.unique}" property must be true when specified as a string.',
            span,
          ),
        ];
      }
    }

    if (content is YamlMap) {
      if (content.nodes.isEmpty) return [];

      if (!content.containsKey(Keyword.per)) {
        return [
          SourceSpanSeverityException(
            'The "${Keyword.unique}" property must include a "${Keyword.per}" '
            'key when defined as a map.',
            span,
          ),
        ];
      }

      return [];
    }

    return [
      SourceSpanSeverityException(
        'The "${Keyword.unique}" property must be a bool or a map with a '
        '"${Keyword.per}" key.',
        span,
      ),
    ];
  }

  List<SourceSpanSeverityException> validateUniquePerFieldsValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var perFields = parseUniquePerFields(content);
    if (perFields == null) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.per}" property must be a field name, a comma '
          'separated list of field names, or a list of field names.',
          span,
        ),
      ];
    }

    if (perFields.isEmpty) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.per}" property must contain at least one field. '
          'Use bare "${Keyword.unique}" for a single-column unique index.',
          span,
        ),
      ];
    }

    if (perFields.contains(parentNodeName)) {
      return [
        SourceSpanSeverityException(
          'The field "$parentNodeName" cannot be included in its own '
          '"${Keyword.unique}" "${Keyword.per}" list.',
          span,
        ),
      ];
    }

    return _validateIndexFieldNames(perFields, span);
  }

  List<SourceSpanSeverityException> validateIndexFieldsValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    if (content is! String) {
      return [
        SourceSpanSeverityException(
          'The "fields" property must have at least one field, (e.g. fields: fieldName).',
          span,
        ),
      ];
    }

    return _validateIndexFieldNames(convertIndexList(content), span);
  }

  /// Validates that [indexFields] reference persisted fields of the current
  /// model, contain no duplicates, and respect the vector-index constraints.
  /// Shared by explicit `indexes` and the `unique(per=...)` shorthand.
  List<SourceSpanSeverityException> _validateIndexFieldNames(
    List<String> indexFields,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var fields = definition.fieldsIncludingInherited;
    var validDatabaseFieldNames = fields
        .where((field) => field.shouldPersist)
        .map((field) => field.name)
        .toSet();

    var missingFieldErrors = indexFields
        .where((field) => !validDatabaseFieldNames.contains(field))
        .map(
          (field) => SourceSpanSeverityException(
            'The field name "$field" is not added to the class or has an !persist scope.',
            span,
          ),
        );

    var duplicateFieldErrors = _duplicatesCount(indexFields).entries
        .where((entry) => entry.value > 1)
        .map(
          (entry) => SourceSpanSeverityException(
            'Duplicated field name "${entry.key}", can only reference a field once per index.',
            span,
          ),
        );

    var hasVectorField = fields
        .where((f) => indexFields.contains(f.name))
        .map((f) => f.type.isVectorType)
        .toSet();

    var vectorErrors = [
      if (hasVectorField.length > 1)
        SourceSpanSeverityException(
          'Mixing vector and non-vector fields in the same index is not allowed.',
          span,
        ),
      if (hasVectorField.any((e) => e) && indexFields.length > 1)
        SourceSpanSeverityException(
          'Only one vector field is allowed in an index.',
          span,
        ),
    ];

    var hasGeographyField = fields
        .where((f) => indexFields.contains(f.name))
        .map((f) => f.type.isGeographyType)
        .toSet();

    var geographyErrors = [
      if (hasGeographyField.length > 1)
        SourceSpanSeverityException(
          'Mixing geography and non-geography fields in the same index is not '
          'allowed.',
          span,
        ),
    ];

    return [
      ...missingFieldErrors,
      ...duplicateFieldErrors,
      ...vectorErrors,
      ...geographyErrors,
    ];
  }

  List<SourceSpanSeverityException> validateIndexDistanceFunctionValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    if (content == null) return [];
    if (content is! String) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.distanceFunction}" property must be a String.',
          span,
        ),
      ];
    }

    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var index = definition.indexes.firstWhere((e) => e.name == parentNodeName);
    var field = definition.findField(index.fields.first);
    if (field == null) return [];

    var validFunctionsPerClassName = {
      for (var className in {'Vector', 'SparseVector'})
        className: {
          VectorDistanceFunction.l2,
          VectorDistanceFunction.innerProduct,
          VectorDistanceFunction.cosine,
          VectorDistanceFunction.l1,
        },
      'HalfVector': {
        VectorDistanceFunction.l2,
        VectorDistanceFunction.innerProduct,
        VectorDistanceFunction.cosine,
        if (index.type == 'hnsw') VectorDistanceFunction.l1,
      },
      'Bit': {
        VectorDistanceFunction.jaccard,
        VectorDistanceFunction.hamming,
      },
    };

    var validFunctions = validFunctionsPerClassName[field.type.className]?.map(
      (e) => e.name,
    );
    if (validFunctions != null && !validFunctions.contains(content)) {
      return [
        SourceSpanSeverityException(
          'Invalid distance function "$content". Allowed values are: '
          '"${validFunctions.join('", "')}".',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateIndexParametersValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var errors = <SourceSpanSeverityException>[];

    if (content is! YamlMap) {
      return [
        SourceSpanSeverityException(
          'The "parameters" property must be a map.',
          span,
        ),
      ];
    }

    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var index = definition.indexes.firstWhere(
      (index) => index.name == parentNodeName,
    );
    if (!index.isVectorIndex) return [];

    Map<String, Set<String>> allowedParamsByType = {
      'hnsw': {'m', 'ef_construction'},
      'ivfflat': {'lists'},
    };

    Map<String, Type> parameterTypes = {
      'm': int,
      'ef_construction': int,
      'lists': int,
    };

    var allowedParams = allowedParamsByType[index.type] ?? <String>{};
    var unknownKeys = content.keys.toSet().difference(allowedParams);
    if (unknownKeys.isNotEmpty) {
      errors.add(
        SourceSpanSeverityException(
          'Unknown parameters for ${index.type} index: "${unknownKeys.join('", "')}". '
          'Allowed parameters are: "${allowedParams.join('", "')}".',
          span,
        ),
      );
    }

    for (var key in content.keys) {
      var value = content[key];
      if (allowedParams.contains(key) &&
          parameterTypes.containsKey(key) &&
          value != null &&
          value.runtimeType != parameterTypes[key]) {
        errors.add(
          SourceSpanSeverityException(
            'The "$key" parameter must be a '
            '${parameterTypes[key]!.toString().toLowerCase()}.',
            span,
          ),
        );
      }
    }

    // If either 'm' or 'ef_construction' parameters are present, validate the
    // HNSW index constraint that ef_construction >= 2 * m.
    if (index.type == 'hnsw' &&
        content['m'] is int? &&
        content['ef_construction'] is int?) {
      var m = content['m'] as int? ?? 16;
      var efConstruction = content['ef_construction'] as int? ?? 64;

      if (efConstruction < 2 * m) {
        String suggestion;
        if (!content.containsKey('m')) {
          suggestion =
              'Set "ef_construction" >= ${2 * m} or declare "m" with '
              'a value <= ${efConstruction ~/ 2}';
        } else if (!content.containsKey('ef_construction')) {
          suggestion =
              'Set "m" <= ${efConstruction ~/ 2} or declare '
              '"ef_construction" with a value >= ${2 * m}';
        } else {
          suggestion =
              'Set "m" <= ${efConstruction ~/ 2} or increase '
              '"ef_construction" to a value >= ${2 * m}';
        }
        errors.add(
          SourceSpanSeverityException(
            'The "ef_construction" parameter must be greater than or equal to '
            '2 * m. $suggestion.',
            span,
          ),
        );
      }
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateIndexType(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    var validIndexTypes = {'btree', 'hash', 'gin', 'gist', 'spgist', 'brin'};

    var definition = documentDefinition;
    if (definition is ModelClassDefinition) {
      var indexFields = definition.fieldsIncludingInherited.where(
        (f) => f.indexes.where((e) => e.name == parentNodeName).isNotEmpty,
      );

      var index = definition.indexes.where((e) => e.name == parentNodeName);
      if (indexFields.any((e) => e.type.className == 'SparseVector') &&
          index.first.type != 'hnsw') {
        return [
          SourceSpanSeverityException(
            'Only "hnsw" index type is supported for "SparseVector" fields.',
            span,
          ),
        ];
      }

      if (indexFields.any((e) => e.type.isVectorType)) {
        validIndexTypes = VectorIndexType.values.map((e) => e.name).toSet();
      }

      if (indexFields.any((e) => e.type.isGeographyType)) {
        validIndexTypes = {'gist', 'spgist'};
      }

      if (content == 'gin' &&
          index.firstOrNull?.ginOperatorClass != GinOperatorClass.trgmOps) {
        var nonJsonbFields = indexFields
            .where((f) => !f.type.isJsonbSerialized)
            .map((f) => f.name)
            .toList();
        if (nonJsonbFields.isNotEmpty) {
          return [
            SourceSpanSeverityException(
              'The "gin" index type requires all indexed fields to be stored '
              'as jsonb columns (fields: ${nonJsonbFields.join(', ')}).',
              span,
            ),
          ];
        }
      }
    }

    if (content is! String || !validIndexTypes.contains(content)) {
      return [
        SourceSpanSeverityException(
          'The "type" property must be one of: ${validIndexTypes.join(', ')}.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateRelationKey(
    String parentNodeName,
    String relation,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;

    if (definition is! ModelClassDefinition) return [];

    if (definition.tableName == null) {
      return [
        SourceSpanSeverityException(
          'The "table" property must be defined in the class to set a relation on a field.',
          span,
        ),
      ];
    }

    var field = definition.findField(parentNodeName);

    if (field == null) return [];

    if (field.type.isListType) {
      var referenceClass = parsedModels
          .findAllByClassName(field.type.generics.first.className)
          .firstOrNull;

      if (referenceClass != null &&
          referenceClass.type.moduleAlias != definition.type.moduleAlias) {
        return [
          SourceSpanSeverityException(
            'A List relation is not allowed on module tables.',
            span,
          ),
        ];
      }
    }

    return [];
  }

  /// Validates that the relation declared on [field] of the sync table
  /// [definition] declares the keys it requires. The values of the declared
  /// keys are validated by their own restrictions.
  List<SourceSpanSeverityException> _validateSyncRelation(
    ModelClassDefinition definition,
    SerializableModelFieldDefinition field,
    dynamic content,
    SourceSpan? span,
  ) {
    var foreignKeyField = definition.foreignKeyField(field);
    if (foreignKeyField == null) return [];

    var declaredKeys = content is YamlMap ? content.keys.toSet() : <dynamic>{};

    if (isSyncSpaceRelation(foreignKeyField)) {
      if (!declaredKeys.contains(Keyword.onDelete)) {
        return [
          SourceSpanSeverityException(syncSpaceRelationOnDeleteError, span),
        ];
      }
      return [];
    }

    if (requiresSyncDeferredRelation(definition, field) &&
        !declaredKeys.contains(Keyword.deferred) &&
        !declaredKeys.contains(Keyword.deferrable)) {
      return [SourceSpanSeverityException(syncRelationDeferredError, span)];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateScopeKey(
    String parentNodeName,
    String key,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ClassDefinition) return [];

    var errors = <SourceSpanSeverityException>[];

    if ((definition is ModelClassDefinition) &&
        (definition.tableName != null) &&
        (parentNodeName == defaultPrimaryKeyName)) {
      errors.add(
        SourceSpanSeverityException(
          'The "${Keyword.scope}" key is not allowed on the "id" field.',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateRequiredKey(
    String parentNodeName,
    String key,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ClassDefinition) return [];

    var field = definition.findField(parentNodeName);
    if (field == null) return [];

    // The 'required' keyword should only be used with nullable fields
    if (!field.type.nullable) {
      return [
        SourceSpanSeverityException(
          'The "required" keyword can only be used with nullable fields. '
          'Non-nullable fields are already required by default.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateTailKey(
    String parentNodeName,
    String key,
    SourceSpan? span,
  ) {
    if (parentNodeName == defaultPrimaryKeyName) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.tail}" keyword is not allowed on the "id" field.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validatePersistKey(
    String parentNodeName,
    String relation,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ModelClassDefinition) return [];

    var errors = <SourceSpanSeverityException>[];

    if (definition.tableName == null) {
      errors.add(
        SourceSpanSeverityException(
          'The "persist" property requires a table to be set on the class.',
          span,
        ),
      );
    } else if (parentNodeName == defaultPrimaryKeyName) {
      return [
        SourceSpanSeverityException(
          'The "${Keyword.persist}" key is not allowed on the "id" field.',
          span,
        ),
      ];
    }

    var field = definition.findField(parentNodeName);
    if (definition.tableName != null && field?.shouldPersist != false) {
      errors.add(
        SourceSpanSeverityException(
          'Fields are persisted by default, the property can be removed.',
          span,
          severity: SourceSpanSeverity.hint,
          tags: [SourceSpanTag.unnecessary],
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateFieldSerializationDataTypeKey(
    String parentNodeName,
    String key,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ClassDefinition) return [];

    var errors = <SourceSpanSeverityException>[];

    if ((definition is ModelClassDefinition) &&
        (definition.tableName != null) &&
        (parentNodeName == defaultPrimaryKeyName)) {
      errors.add(
        SourceSpanSeverityException(
          'The "${Keyword.serializationDataType}" key is not allowed on the "id" field.',
          span,
        ),
      );
    }

    var field = definition.fields
        .where((f) => f.name == parentNodeName)
        .firstOrNull;
    if (field != null &&
        !field.type.isColumnSerializable &&
        !field.type.isColumnStructured) {
      errors.add(
        SourceSpanSeverityException(
          'The "${Keyword.serializationDataType}" key is only valid on serializable '
          'field types (e.g. lists, maps, serializable models or custom classes).',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateRelationName(
    String parentNodeName,
    dynamic name,
    SourceSpan? span,
  ) {
    var classDefinition = documentDefinition;
    if (classDefinition is! ModelClassDefinition) return [];

    if (name is! String) {
      return [
        SourceSpanSeverityException(
          'The property must be a String.',
          span,
        ),
      ];
    }

    var field = classDefinition.findField(parentNodeName);
    if (field == null) return [];

    var foreignFields = parsedModels.findNamedForeignRelationFields(
      classDefinition,
      field,
    );

    var foreignClassName = parsedModels.extractReferenceClassName(
      field,
    );
    if (foreignFields.isEmpty) {
      return [
        SourceSpanSeverityException(
          'There is no named relation with name "$name" on the class "$foreignClassName".',
          span,
        ),
      ];
    }

    if (foreignFields.length > 1) {
      return [
        SourceSpanSeverityException(
          'Unable to resolve ambiguous relation, there are several named relations with name "$name" on the class "$foreignClassName".',
          span,
        ),
      ];
    }

    if (_isImplicitManyToManyRelation(field, foreignFields.first)) {
      return [
        SourceSpanSeverityException(
          'A named relation to another list field is not supported.',
          span,
        ),
      ];
    }

    if (!_isForeignKeyDefinedOnAnySide(field, foreignFields)) {
      return [
        SourceSpanSeverityException(
          'The relation is ambiguous, unable to resolve which side should hold '
          'the relation. Use either the "fk" or "field=" properties to mark '
          'the side that holds the foreign key. E.g. relation(name=$name, fk)',
          span,
        ),
      ];
    }

    var isLocalFieldForeignKeyOrigin =
        field.relation?.isForeignKeyOrigin == true;
    if (!isLocalFieldForeignKeyOrigin &&
        _isOneToOneObjectRelation(field, classDefinition) &&
        !_hasUniqueFieldIndex(foreignFields.first)) {
      return [
        SourceSpanSeverityException(
          'The referenced field "${foreignFields.first.name}" does not have a unique index which is required to be used in a one-to-one relation.',
          span,
        ),
      ];
    }

    return [];
  }

  List<SourceSpanSeverityException> validateEnumDefaultValue(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    if (content is! String) {
      return [
        SourceSpanSeverityException(
          'The "default" property must be a String.',
          span,
        ),
      ];
    }

    var definition = documentDefinition;
    if (definition is! EnumDefinition) return [];
    final values = definition.values;
    if (values.any((value) => value.name == content)) return [];
    return [
      SourceSpanSeverityException(
        '"$content" is not a valid default value. Allowed values are: ${values.map((e) => e.name).join(', ')}.',
        span,
      ),
    ];
  }

  List<SourceSpanSeverityException> validateEnumValues(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    if (content is! YamlList) {
      return [
        SourceSpanSeverityException(
          'The "values" key must contain a list of either strings or maps with property values.',
          span,
        ),
      ];
    }

    var enumCount = _countEnumNames(content);

    var nodeExceptions = content.nodes.map((node) {
      if (node is YamlScalar && node.value is String) {
        return _validateSimpleEnumValue(node, enumCount);
      }

      if (node is YamlMap && node.nodes.isNotEmpty) {
        return _validateEnhancedEnumValue(node, enumCount);
      }

      return SourceSpanSeverityException(
        'The "values" key must contain a list of either strings or maps with property values.',
        node.span,
      );
    });

    return nodeExceptions.whereType<SourceSpanSeverityException>().toList();
  }

  Map<String, int> _countEnumNames(YamlList content) {
    var enumNames = <String>[];
    for (var node in content.nodes) {
      if (node is YamlScalar && node.value is String) {
        enumNames.add(node.value as String);
      } else if (node is YamlMap && node.nodes.isNotEmpty) {
        var firstKey = node.nodes.keys.first;
        if (firstKey is YamlScalar && firstKey.value is String) {
          enumNames.add(firstKey.value as String);
        }
      }
    }
    return _duplicatesCount(enumNames).cast<String, int>();
  }

  SourceSpanSeverityException? _validateEnumValueName(
    String enumValue,
    SourceSpan? span,
    Map<String, int> enumCount,
  ) {
    if (!StringValidators.isValidEnumName(enumValue)) {
      return SourceSpanSeverityException(
        'Enum values must be valid dart enums.',
        span,
      );
    }

    if (enumCount[enumValue] != 1) {
      return SourceSpanSeverityException(
        'Enum values must be unique.',
        span,
      );
    }

    if (_globallyRestrictedKeywords.contains(enumValue)) {
      return SourceSpanSeverityException(
        'The enum value "$enumValue" is reserved and cannot be used.',
        span,
      );
    }

    return null;
  }

  SourceSpanSeverityException? _validateSimpleEnumValue(
    YamlScalar node,
    Map<String, int> enumCount,
  ) {
    return _validateEnumValueName(node.value as String, node.span, enumCount);
  }

  SourceSpanSeverityException? _validateEnhancedEnumValue(
    YamlMap node,
    Map<String, int> enumCount,
  ) {
    var firstEntry = node.nodes.entries.first;
    var keyNode = firstEntry.key;

    if (keyNode is! YamlScalar) {
      return SourceSpanSeverityException(
        'Enum value name must be a string.',
        node.span,
      );
    }

    var enumValueName = keyNode.value;
    if (enumValueName is! String) {
      return SourceSpanSeverityException(
        'Enum value name must be a string.',
        keyNode.span,
      );
    }

    var nameError = _validateEnumValueName(
      enumValueName,
      keyNode.span,
      enumCount,
    );
    if (nameError != null) return nameError;

    return _validateEnumValueProperties(
      enumValueName,
      firstEntry,
      keyNode.span,
    );
  }

  SourceSpanSeverityException? _validateEnumValueProperties(
    String enumValueName,
    MapEntry<dynamic, YamlNode> entry,
    SourceSpan? span,
  ) {
    final enumDef = documentDefinition;
    if (enumDef is! EnumDefinition) return null;

    final valueNode = entry.value;
    final providedProperties = <String>{};
    if (valueNode is YamlMap) {
      for (final key in valueNode.keys) {
        if (key is String) {
          providedProperties.add(key);
        }
      }
    }

    // Check for missing required properties
    for (final property in enumDef.properties) {
      if (property.isRequired && !providedProperties.contains(property.name)) {
        return SourceSpanSeverityException(
          'Required property "${property.name}" is missing for enum value "$enumValueName".',
          span,
        );
      }
    }

    // Check for undefined properties
    final definedPropertyNames = enumDef.properties.map((p) => p.name).toSet();
    for (final providedProperty in providedProperties) {
      if (!definedPropertyNames.contains(providedProperty)) {
        return SourceSpanSeverityException(
          'Property "$providedProperty" is not defined for enum "${enumDef.className}".',
          span,
        );
      }
    }

    return null;
  }

  List<SourceSpanSeverityException> validateEnumProperties(
    String parentNodeName,
    dynamic content,
    SourceSpan? span,
  ) {
    if (content is! YamlMap) {
      return [
        SourceSpanSeverityException(
          'The value of the "properties" key must be a map.',
          span,
        ),
      ];
    }

    var errors = <SourceSpanSeverityException>[];

    for (var entry in content.nodes.entries) {
      var entryErrors = _validateEnumPropertyEntry(entry, span);
      errors.addAll(entryErrors);
    }

    return errors;
  }

  List<SourceSpanSeverityException> _validateEnumPropertyEntry(
    MapEntry<dynamic, YamlNode> entry,
    SourceSpan? fallbackSpan,
  ) {
    var keyNode = entry.key;
    var valueNode = entry.value;

    if (keyNode is! YamlScalar || valueNode is! YamlScalar) {
      return [
        SourceSpanSeverityException(
          'Enum property entries must be scalar values.',
          fallbackSpan,
        ),
      ];
    }

    var errors = <SourceSpanSeverityException>[];

    var nameErrors = _validateEnumPropertyName(keyNode);
    errors.addAll(nameErrors);

    if (keyNode.value is! String) return errors;

    var valueErrors = _validateEnumPropertyValue(valueNode);
    errors.addAll(valueErrors);

    return errors;
  }

  List<SourceSpanSeverityException> _validateEnumPropertyName(
    YamlScalar keyNode,
  ) {
    var propertyName = keyNode.value;
    var errors = <SourceSpanSeverityException>[];

    if (propertyName is! String) {
      errors.add(
        SourceSpanSeverityException(
          'Enum property names must be strings.',
          keyNode.span,
        ),
      );
      return errors;
    }

    if (!StringValidators.isValidFieldName(propertyName)) {
      errors.add(
        SourceSpanSeverityException(
          'Enum property names must be valid Dart variable names (e.g. camelCaseString).',
          keyNode.span,
        ),
      );
    }

    if (_globallyRestrictedKeywords.contains(propertyName)) {
      errors.add(
        SourceSpanSeverityException(
          'The enum property name "$propertyName" is reserved and cannot be used.',
          keyNode.span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> _validateEnumPropertyValue(
    YamlScalar valueNode,
  ) {
    var propertyValue = valueNode.value;
    var errors = <SourceSpanSeverityException>[];

    if (propertyValue is! String) {
      errors.add(
        SourceSpanSeverityException(
          'Enum property values must be a type and can optionally contain a default key (e.g. "int" or "String, default=\'value\'").',
          valueNode.span,
        ),
      );
      return errors;
    }

    var typeError = _validateEnumPropertyType(propertyValue, valueNode.span);
    if (typeError != null) errors.add(typeError);

    var modifierErrors = _validateEnumPropertyModifiers(
      propertyValue,
      valueNode.span,
    );
    errors.addAll(modifierErrors);

    return errors;
  }

  static const _supportedPropertyTypes = ['int', 'double', 'bool', 'String'];

  SourceSpanSeverityException? _validateEnumPropertyType(
    String propertyValue,
    SourceSpan? span,
  ) {
    var type = propertyValue.split(',').first.trim();
    var baseType = type.endsWith('?')
        ? type.substring(0, type.length - 1)
        : type;

    if (!_supportedPropertyTypes.contains(baseType)) {
      return SourceSpanSeverityException(
        'The property type "$type" is not supported. Supported types are: ${_supportedPropertyTypes.join(', ')}.',
        span,
      );
    }

    return null;
  }

  List<SourceSpanSeverityException> _validateEnumPropertyModifiers(
    String propertyValue,
    SourceSpan? span,
  ) {
    var parts = propertyValue.split(',').map((s) => s.trim()).toList();
    var errors = <SourceSpanSeverityException>[];

    for (var i = 1; i < parts.length; i++) {
      var modifier = parts[i];
      if (!modifier.startsWith('default=')) {
        errors.add(
          SourceSpanSeverityException(
            'Invalid property modifier "$modifier". Only "default=value" is supported.',
            span,
          ),
        );
      }
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateDefaultKey(
    String parentNodeName,
    String relation,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ClassDefinition) return [];

    var field = definition.findField(parentNodeName);
    if (field == null) return [];

    var errors = <SourceSpanSeverityException>[];

    if (field.type.defaultValueType == null &&
        _supportsDefaultValueValidation(field.type)) {
      errors.add(
        SourceSpanSeverityException(
          'The "default" key is not supported for "${field.type.className}" types',
          span,
        ),
      );
    }

    if ((definition is ModelClassDefinition) &&
        (definition.tableName != null) &&
        (parentNodeName == defaultPrimaryKeyName)) {
      var besidePersistKey = (field.type.className == 'int')
          ? 'Either omit the default key or use the'
          : 'Use either the "${Keyword.defaultModelKey}" key or the';
      errors.add(
        SourceSpanSeverityException(
          'The "${Keyword.defaultKey}" key is not allowed on the "id" field. '
          '$besidePersistKey "${Keyword.defaultPersistKey}" key instead.',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateDefaultModelKey(
    String parentNodeName,
    String relation,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ClassDefinition) return [];

    var field = definition.findField(parentNodeName);
    if (field == null) return [];

    var errors = <SourceSpanSeverityException>[];

    if (field.type.defaultValueType == null &&
        _supportsDefaultValueValidation(field.type)) {
      errors.add(
        SourceSpanSeverityException(
          'The "defaultModel" key is not supported for "${field.type.className}" types',
          span,
        ),
      );
    }

    return errors;
  }

  List<SourceSpanSeverityException> validateDefaultPersistKey(
    String parentNodeName,
    String relation,
    SourceSpan? span,
  ) {
    var definition = documentDefinition;
    if (definition is! ClassDefinition) return [];

    var field = definition.findField(parentNodeName);
    if (field == null) return [];

    var errors = <SourceSpanSeverityException>[];

    if (field.type.defaultValueType == null &&
        _supportsDefaultValueValidation(field.type)) {
      errors.add(
        SourceSpanSeverityException(
          'The "defaultPersist" key is not supported for "${field.type.className}" types',
          span,
        ),
      );
    }

    if (field.hasOnlyDatabaseDefaults && !field.type.nullable) {
      errors.add(
        SourceSpanSeverityException(
          'When setting only the "defaultPersist" key, its type should be nullable',
          span,
        ),
      );
    }

    /// We perform this check here instead of using [mutuallyExclusiveKeys] because our
    /// concern is specifically whether the field should be persisted in the database.
    /// Using "persist" is allowed, while using "!persist" is not allowed.
    if (!field.shouldPersist) {
      errors.add(
        SourceSpanSeverityException(
          'The "defaultPersist" property is mutually exclusive with the "!persist" property.',
          span,
        ),
      );
    }

    return errors;
  }

  Map<dynamic, int> _duplicatesCount(List<dynamic> list) {
    Map<dynamic, int> valueCount = {};
    for (var listValue in list) {
      valueCount.update(listValue, (value) => value + 1, ifAbsent: () => 1);
    }

    return valueCount;
  }

  bool _isNoValidationType(String type) {
    return type.startsWith('package:') || type.startsWith('project:');
  }

  /// Whether default value keys should be validated against this type.
  ///
  /// False for unknown/invalid types: those already get their own
  /// "invalid datatype" (or "module not found") error, and reporting that a
  /// default key is "not supported" for a type that does not exist is
  /// misleading. Inline custom types ("package:"/"project:", including the
  /// degenerate bare forms) skip type validation entirely, so default keys on
  /// them must still be validated.
  bool _supportsDefaultValueValidation(TypeDefinition type) {
    var url = type.url;
    return _isValidFieldType(type) ||
        url == 'package' ||
        url == 'project' ||
        (url != null && _isNoValidationType(url));
  }

  /// Whether [type] is accepted as a field datatype. Shared with
  /// [_validateFieldDataType] so that the default key validation cannot start
  /// disagreeing with the datatype validation about which types are valid.
  bool _isValidFieldType(TypeDefinition type) {
    return TypeValidators.isValidType(
      type,
      TypeValidationOptions(
        extraClasses: config.extraClasses,
        modelTypeValidator: _isModelType,
        allowSerializableDartType: true,
      ),
    );
  }

  bool _isUnresolvedModuleType(TypeDefinition type) {
    if (!type.isModuleType) return false;

    var moduleAlias = type.moduleAlias;
    if (moduleAlias == null) return false;

    return !parsedModels.moduleNames.contains(moduleAlias);
  }

  bool _isModelType(TypeDefinition type) {
    var className = type.className;

    var definitions = parsedModels.classNames[className];

    if (definitions == null) return false;
    if (definitions.isEmpty) return false;

    var referenceClasses = definitions.whereType<ClassDefinition>();

    if (referenceClasses.isNotEmpty) {
      return referenceClasses.any(
        (e) =>
            e.type.moduleAlias == type.moduleAlias ||
            // When no url specified (moduleAlias null), accept shared models
            // since name is enforced to be unique between all models.
            (type.moduleAlias == null && e.isSharedModel),
      );
    }

    return true;
  }

  bool _hasTableDefined(SerializableModelDefinition classDefinition) {
    if (classDefinition is! ModelClassDefinition) return false;

    return classDefinition.tableName != null;
  }

  Set<ClassDefinition> _extractAllClassDefinitionsFromType(
    TypeDefinition fieldType,
  ) {
    var classDefinitions = <ClassDefinition>{};

    if (fieldType.generics.isNotEmpty) {
      for (var generic in fieldType.generics) {
        classDefinitions.addAll(_extractAllClassDefinitionsFromType(generic));
      }
    }

    var className = fieldType.className;
    var definition = parsedModels.findByClassName(className);

    if (definition is ClassDefinition) classDefinitions.add(definition);

    return classDefinitions;
  }

  ClassDefinition? _getParentClass(ClassDefinition currentClass) {
    if (currentClass.extendsClass is! ResolvedInheritanceDefinition) {
      return null;
    }

    return (currentClass.extendsClass as ResolvedInheritanceDefinition)
        .classDefinition;
  }

  /// Traverses up the class hierarchy from [currentModel], applying [predicate] to each parent.
  /// Returns the first non-null result from [predicate], or `null` if no match is found.
  ///
  /// ```dart
  /// var serverOnlyAncestor = _findInParentHierarchy(
  ///   currentModel,
  ///  (ClassDefinition ancestor) => ancestor.serverOnly ? ancestor : null,
  /// );
  /// ```
  T? _findInParentHierarchy<T>(
    ClassDefinition currentModel,
    T? Function(ClassDefinition) predicate,
  ) {
    var parentModel = _getParentClass(currentModel);

    while (parentModel != null) {
      var result = predicate(parentModel);
      if (result != null) return result;

      parentModel = _getParentClass(parentModel);
    }

    return null;
  }

  ModelClassDefinition? _findTableClassInParentClasses(
    ModelClassDefinition currentModel,
  ) {
    return _findInParentHierarchy(
      currentModel,
      (ancestor) =>
          ancestor is ModelClassDefinition && ancestor.tableName != null
          ? ancestor
          : null,
    );
  }

  ClassDefinition? _findServerOnlyClassInParentClasses(
    ClassDefinition currentModel,
  ) {
    return _findInParentHierarchy(
      currentModel,
      (ancestor) => ancestor.serverOnly ? ancestor : null,
    );
  }

  ClassDefinition? _findAncestorWithDuplicatedFieldName(
    ClassDefinition currentModel,
    String fieldName,
  ) {
    return _findInParentHierarchy(
      currentModel,
      (ancestor) {
        var parentFieldNames = ancestor.fields.map((field) => field.name);

        if (parentFieldNames.contains(fieldName)) {
          return ancestor;
        }

        return null;
      },
    );
  }

  SerializableModelFieldDefinition? _findFieldWithDuplicatedName(
    ClassDefinition currentModel,
    String fieldName,
  ) {
    return _findInParentHierarchy(
      currentModel,
      (ancestor) {
        return ancestor.fields
            .where((field) => field.name == fieldName)
            .firstOrNull;
      },
    );
  }

  List<SerializableModelFieldDefinition> _findFieldsWithColumn(
    ModelClassDefinition currentModel,
    String column,
  ) {
    return currentModel.fields
        .where((field) => field.columnName == column)
        .toList();
  }

  List<SerializableModelFieldDefinition> _findFieldsWithJsonKey(
    ClassDefinition currentModel,
    String jsonKey,
  ) {
    return currentModel.fields
        .where((field) => field.jsonKey == jsonKey)
        .toList();
  }

  String? _relationForeignKeyFieldName(RelationDefinition? relation) {
    return switch (relation) {
      ObjectRelationDefinition(:final fieldName) => fieldName,
      UnresolvedObjectRelationDefinition(:final fieldName) => fieldName,
      UnresolvableObjectRelationDefinition(
        :final objectRelationDefinition,
      ) =>
        objectRelationDefinition.fieldName,
      _ => null,
    };
  }

  bool _isYamlTrue(dynamic content) {
    return content == true ||
        (content is String && content.toLowerCase() == 'true');
  }
}
