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
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart'
    as _ipulbpi2;
import 'package:serverpod_offline_sync_test_shared/serverpod_offline_sync_test_shared.dart'
    as _i2ap9bqs;

import 'address.dart' as _ilb4pipw;
import 'city.dart' as _ior3absd;
import 'company.dart' as _i6pnc270;
import 'fk_chain/cascade_middle.dart' as _ivwxm81w;
import 'fk_chain/middle_cascade_child.dart' as _ih0wcufc;
import 'fk_chain/middle_set_null_child.dart' as _ifjezkfx;
import 'fk_chain/restrict_blocker.dart' as _i4k28i3g;
import 'fk_chain/root.dart' as _ifk56fcw;
import 'fk_chain/set_null_cascade_child.dart' as _ideurard;
import 'fk_chain/set_null_middle.dart' as _icv70ksq;
import 'fk_chain/set_null_restrict_child.dart' as _ix62gjf0;
import 'fk_chain/set_null_set_null_child.dart' as _ihkyqxiw;
import 'local_space_links.dart' as _ipm9mn6m;
import 'organization.dart' as _irjtvpke;
import 'person.dart' as _iensfz4m;
import 'required_cascade_child.dart' as _ivx9jyda;
import 'required_no_action_child.dart' as _itlfbi2f;
import 'restrict_child.dart' as _isrf0aof;
import 'sync_document.dart' as _ix6xayzv;
import 'town.dart' as _iytblq2r;
import 'types.dart' as _iwxwszsz;
import 'types_enum.dart' as _ire5m5mj;
import 'unique.dart' as _ivpwn84u;
import 'unique_cascade_child.dart' as _ixnh46zn;
import 'unique_cascade_reference.dart' as _i0zcsmnb;
import 'unique_composite.dart' as _iv4klbbv;
import 'unique_discriminator.dart' as _ixfoa5hm;
import 'unique_fk_pair.dart' as _i5m48tdh;
import 'unique_mixed_fk.dart' as _iokqgjqx;
import 'unique_no_release.dart' as _i91ey4jd;
import 'unique_nullable.dart' as _idc55xas;
import 'unique_overlapping.dart' as _ippyxdoe;
import 'unique_set_default_child.dart' as _imetod6b;
import 'unique_set_null_child.dart' as _iy3qfphx;
import 'unique_uuid.dart' as _i5jtfsbn;
export 'address.dart';
export 'city.dart';
export 'company.dart';
export 'fk_chain/cascade_middle.dart';
export 'fk_chain/middle_cascade_child.dart';
export 'fk_chain/middle_set_null_child.dart';
export 'fk_chain/restrict_blocker.dart';
export 'fk_chain/root.dart';
export 'fk_chain/set_null_cascade_child.dart';
export 'fk_chain/set_null_middle.dart';
export 'fk_chain/set_null_restrict_child.dart';
export 'fk_chain/set_null_set_null_child.dart';
export 'local_space_links.dart';
export 'organization.dart';
export 'person.dart';
export 'required_cascade_child.dart';
export 'required_no_action_child.dart';
export 'restrict_child.dart';
export 'sync_document.dart';
export 'town.dart';
export 'types.dart';
export 'types_enum.dart';
export 'unique.dart';
export 'unique_cascade_child.dart';
export 'unique_cascade_reference.dart';
export 'unique_composite.dart';
export 'unique_discriminator.dart';
export 'unique_fk_pair.dart';
export 'unique_mixed_fk.dart';
export 'unique_no_release.dart';
export 'unique_nullable.dart';
export 'unique_overlapping.dart';
export 'unique_set_default_child.dart';
export 'unique_set_null_child.dart';
export 'unique_uuid.dart';
export 'client.dart';
export 'sync_tables.dart';

class Protocol extends _isd.DatabaseSerializationManager
    implements _isd.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ilb4pipw.Address>,
          _isc.getType<_ior3absd.City>,
          _isc.getType<_i6pnc270.Company>,
          _isc.getType<_ivwxm81w.FkChainCascadeMiddle>,
          _isc.getType<_ih0wcufc.FkChainMiddleCascadeChild>,
          _isc.getType<_ifjezkfx.FkChainMiddleSetNullChild>,
          _isc.getType<_i4k28i3g.FkChainRestrictBlocker>,
          _isc.getType<_ifk56fcw.FkChainRoot>,
          _isc.getType<_ideurard.FkChainSetNullCascadeChild>,
          _isc.getType<_icv70ksq.FkChainSetNullMiddle>,
          _isc.getType<_ix62gjf0.FkChainSetNullRestrictChild>,
          _isc.getType<_ihkyqxiw.FkChainSetNullSetNullChild>,
          _isc.getType<_ipm9mn6m.LocalSpaceLinks>,
          _isc.getType<_irjtvpke.Organization>,
          _isc.getType<_iensfz4m.Person>,
          _isc.getType<_ivx9jyda.RequiredCascadeChild>,
          _isc.getType<_itlfbi2f.RequiredNoActionChild>,
          _isc.getType<_isrf0aof.RestrictChild>,
          _isc.getType<_ix6xayzv.SyncDocument>,
          _isc.getType<_iytblq2r.Town>,
          _isc.getType<_iwxwszsz.Types>,
          _isc.getType<_ire5m5mj.TypesEnum>,
          _isc.getType<_ivpwn84u.Unique>,
          _isc.getType<_ixnh46zn.UniqueCascadeChild>,
          _isc.getType<_i0zcsmnb.UniqueCascadeReference>,
          _isc.getType<_iv4klbbv.UniqueComposite>,
          _isc.getType<_ixfoa5hm.UniqueDiscriminator>,
          _isc.getType<_i5m48tdh.UniqueFkPair>,
          _isc.getType<_iokqgjqx.UniqueMixedFk>,
          _isc.getType<_i91ey4jd.UniqueNoRelease>,
          _isc.getType<_idc55xas.UniqueNullable>,
          _isc.getType<_ippyxdoe.UniqueOverlapping>,
          _isc.getType<_imetod6b.UniqueSetDefaultChild>,
          _isc.getType<_iy3qfphx.UniqueSetNullChild>,
          _isc.getType<_i5jtfsbn.UniqueUuid>,
          _isc.getType<_ilb4pipw.Address?>,
          _isc.getType<_ior3absd.City?>,
          _isc.getType<_i6pnc270.Company?>,
          _isc.getType<_ivwxm81w.FkChainCascadeMiddle?>,
          _isc.getType<_ih0wcufc.FkChainMiddleCascadeChild?>,
          _isc.getType<_ifjezkfx.FkChainMiddleSetNullChild?>,
          _isc.getType<_i4k28i3g.FkChainRestrictBlocker?>,
          _isc.getType<_ifk56fcw.FkChainRoot?>,
          _isc.getType<_ideurard.FkChainSetNullCascadeChild?>,
          _isc.getType<_icv70ksq.FkChainSetNullMiddle?>,
          _isc.getType<_ix62gjf0.FkChainSetNullRestrictChild?>,
          _isc.getType<_ihkyqxiw.FkChainSetNullSetNullChild?>,
          _isc.getType<_ipm9mn6m.LocalSpaceLinks?>,
          _isc.getType<_irjtvpke.Organization?>,
          _isc.getType<_iensfz4m.Person?>,
          _isc.getType<_ivx9jyda.RequiredCascadeChild?>,
          _isc.getType<_itlfbi2f.RequiredNoActionChild?>,
          _isc.getType<_isrf0aof.RestrictChild?>,
          _isc.getType<_ix6xayzv.SyncDocument?>,
          _isc.getType<_iytblq2r.Town?>,
          _isc.getType<_iwxwszsz.Types?>,
          _isc.getType<_ire5m5mj.TypesEnum?>,
          _isc.getType<_ivpwn84u.Unique?>,
          _isc.getType<_ixnh46zn.UniqueCascadeChild?>,
          _isc.getType<_i0zcsmnb.UniqueCascadeReference?>,
          _isc.getType<_iv4klbbv.UniqueComposite?>,
          _isc.getType<_ixfoa5hm.UniqueDiscriminator?>,
          _isc.getType<_i5m48tdh.UniqueFkPair?>,
          _isc.getType<_iokqgjqx.UniqueMixedFk?>,
          _isc.getType<_i91ey4jd.UniqueNoRelease?>,
          _isc.getType<_idc55xas.UniqueNullable?>,
          _isc.getType<_ippyxdoe.UniqueOverlapping?>,
          _isc.getType<_imetod6b.UniqueSetDefaultChild?>,
          _isc.getType<_iy3qfphx.UniqueSetNullChild?>,
          _isc.getType<_i5jtfsbn.UniqueUuid?>,
          _isc.getType<List<_iensfz4m.Person>>,
          _isc.getType<List<_iensfz4m.Person>?>,
          _isc.getType<List<_irjtvpke.Organization>>,
          _isc.getType<List<_irjtvpke.Organization>?>,
          _isc.getType<List<int>>,
          _isc.getType<List<int>?>,
          _isc.getType<List<dynamic>>,
          _isc.getType<dynamic>,
        ],
        modules: const [
          _iacc.Protocol.new,
          _ipulbpi2.Protocol.new,
          _i2ap9bqs.Protocol.new,
        ],
        classNames: const [
          'Address',
          'City',
          'Company',
          'FkChainCascadeMiddle',
          'FkChainMiddleCascadeChild',
          'FkChainMiddleSetNullChild',
          'FkChainRestrictBlocker',
          'FkChainRoot',
          'FkChainSetNullCascadeChild',
          'FkChainSetNullMiddle',
          'FkChainSetNullRestrictChild',
          'FkChainSetNullSetNullChild',
          'LocalSpaceLinks',
          'Organization',
          'Person',
          'RequiredCascadeChild',
          'RequiredNoActionChild',
          'RestrictChild',
          'SyncDocument',
          'Town',
          'Types',
          'TypesEnum',
          'Unique',
          'UniqueCascadeChild',
          'UniqueCascadeReference',
          'UniqueComposite',
          'UniqueDiscriminator',
          'UniqueFkPair',
          'UniqueMixedFk',
          'UniqueNoRelease',
          'UniqueNullable',
          'UniqueOverlapping',
          'UniqueSetDefaultChild',
          'UniqueSetNullChild',
          'UniqueUuid',
        ],
      );

  static List<_isd.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iacc.Protocol() is _isd.DatabaseSerializationManager
        ? (_iacc.Protocol() as _isd.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
    ..._ipulbpi2.Protocol() is _isd.DatabaseSerializationManager
        ? (_ipulbpi2.Protocol() as _isd.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
  ];

  static List<_isd.TableDefinition> get _ownTableDefinitions => [
    _isd.TableDefinition(
      name: 'address',
      dartName: 'Address',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'street',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'inhabitantId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'address_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'address_fk_1',
          columns: ['inhabitantId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'address__inhabitantId__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'inhabitantId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'city',
      dartName: 'City',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'city_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'company',
      dartName: 'Company',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'townId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
          columnDefault: '\'550e8400-e29b-41d4-a716-446655440000\'',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'company_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'company_fk_1',
          columns: ['townId'],
          referenceTable: 'town',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setDefault,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_cascade_middle',
      dartName: 'FkChainCascadeMiddle',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'rootId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_cascade_middle_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_cascade_middle_fk_1',
          columns: ['rootId'],
          referenceTable: 'fk_chain_root',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_middle_cascade_child',
      dartName: 'FkChainMiddleCascadeChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'restrictBlockerId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_middle_cascade_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_middle_cascade_child_fk_1',
          columns: ['restrictBlockerId'],
          referenceTable: 'fk_chain_restrict_blocker',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_middle_set_null_child',
      dartName: 'FkChainMiddleSetNullChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'restrictBlockerId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_middle_set_null_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_middle_set_null_child_fk_1',
          columns: ['restrictBlockerId'],
          referenceTable: 'fk_chain_restrict_blocker',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setNull,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_restrict_blocker',
      dartName: 'FkChainRestrictBlocker',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'cascadeMiddleId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_restrict_blocker_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_restrict_blocker_fk_1',
          columns: ['cascadeMiddleId'],
          referenceTable: 'fk_chain_cascade_middle',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_root',
      dartName: 'FkChainRoot',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_root_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_set_null_cascade_child',
      dartName: 'FkChainSetNullCascadeChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'setNullMiddleId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_cascade_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_cascade_child_fk_1',
          columns: ['setNullMiddleId'],
          referenceTable: 'fk_chain_set_null_middle',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_set_null_middle',
      dartName: 'FkChainSetNullMiddle',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'cascadeMiddleId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_middle_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_middle_fk_1',
          columns: ['cascadeMiddleId'],
          referenceTable: 'fk_chain_cascade_middle',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setNull,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_set_null_restrict_child',
      dartName: 'FkChainSetNullRestrictChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'setNullMiddleId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_restrict_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_restrict_child_fk_1',
          columns: ['setNullMiddleId'],
          referenceTable: 'fk_chain_set_null_middle',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'fk_chain_set_null_set_null_child',
      dartName: 'FkChainSetNullSetNullChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'setNullMiddleId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_set_null_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'fk_chain_set_null_set_null_child_fk_1',
          columns: ['setNullMiddleId'],
          referenceTable: 'fk_chain_set_null_middle',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setNull,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'local_space_links',
      dartName: 'LocalSpaceLinks',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'preferredSpaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'activeSpaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'sourceSpaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'targetSpaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'local_space_links_fk_0',
          columns: ['preferredSpaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'local_space_links_fk_1',
          columns: ['activeSpaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'local_space_links_fk_2',
          columns: ['sourceSpaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'local_space_links_fk_3',
          columns: ['targetSpaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'organization',
      dartName: 'Organization',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'cityId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'organization_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'organization_fk_1',
          columns: ['cityId'],
          referenceTable: 'city',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'person',
      dartName: 'Person',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'surname',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'organizationId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'oldCompanyId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'cityId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'person_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'person_fk_1',
          columns: ['organizationId'],
          referenceTable: 'organization',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'person_fk_2',
          columns: ['oldCompanyId'],
          referenceTable: 'company',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'person_fk_3',
          columns: ['cityId'],
          referenceTable: 'city',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'required_cascade_child',
      dartName: 'RequiredCascadeChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'required_cascade_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'required_cascade_child_fk_1',
          columns: ['parentId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'required_no_action_child',
      dartName: 'RequiredNoActionChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'required_no_action_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'required_no_action_child_fk_1',
          columns: ['parentId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'restrict_child',
      dartName: 'RestrictChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'restrict_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'restrict_child_fk_1',
          columns: ['parentId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'town',
      dartName: 'Town',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'cityId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'mayorId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'town_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'town_fk_1',
          columns: ['cityId'],
          referenceTable: 'city',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'town_fk_2',
          columns: ['mayorId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setNull,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'types',
      dartName: 'Types',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'aBool',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isd.ColumnDefinition(
          name: 'aDateTime',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isd.ColumnDefinition(
          name: 'aText',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'anInt',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'anInt64',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'BigInt',
        ),
        _isd.ColumnDefinition(
          name: 'aReal',
          columnType: _isd.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isd.ColumnDefinition(
          name: 'aBlob',
          columnType: _isd.ColumnType.bytea,
          isNullable: false,
          dartType: 'dart:typed_data:ByteData',
        ),
        _isd.ColumnDefinition(
          name: 'anEnum',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'protocol:TypesEnum?',
        ),
        _isd.ColumnDefinition(
          name: 'optionalText',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'optionalUuid',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'jsonDocument',
          columnType: _isd.ColumnType.json,
          isNullable: true,
          dartType: 'protocol:SyncDocument?',
        ),
        _isd.ColumnDefinition(
          name: 'jsonbDocument',
          columnType: _isd.ColumnType.jsonb,
          isNullable: true,
          dartType: 'protocol:SyncDocument?',
        ),
        _isd.ColumnDefinition(
          name: 'jsonbNumbers',
          columnType: _isd.ColumnType.jsonb,
          isNullable: true,
          dartType: 'List<int>?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'types_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'types_fk_1',
          columns: ['parentId'],
          referenceTable: 'types',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'types_a_text_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'aText',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique',
      dartName: 'Unique',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique__spaceId__name__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_cascade_child',
      dartName: 'UniqueCascadeChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_cascade_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_cascade_child_fk_1',
          columns: ['parentId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_cascade_child__spaceId__name__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_cascade_reference',
      dartName: 'UniqueCascadeReference',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_cascade_reference_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_cascade_reference_fk_1',
          columns: ['parentId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_cascade_reference__parentId__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'parentId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_composite',
      dartName: 'UniqueComposite',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'scope',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'value',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_composite_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_composite__spaceId__scope__value__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'scope',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'value',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_discriminator',
      dartName: 'UniqueDiscriminator',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'categoryId',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_discriminator_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName:
              'unique_discriminator__spaceId__categoryId__name__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'categoryId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_fk_pair',
      dartName: 'UniqueFkPair',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'leftId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'rightId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_fk_pair_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_fk_pair_fk_1',
          columns: ['leftId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.noAction,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_fk_pair_fk_2',
          columns: ['rightId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setNull,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_fk_pair_parents',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'leftId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'rightId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_mixed_fk',
      dartName: 'UniqueMixedFk',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_mixed_fk_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_mixed_fk_fk_1',
          columns: ['parentId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_mixed_fk_name_parent',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'name',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'parentId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_no_release',
      dartName: 'UniqueNoRelease',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'categoryId',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'value',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_no_release_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_no_release__spaceId__categoryId__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'categoryId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isd.IndexDefinition(
          indexName: 'unique_no_release__spaceId__value__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'value',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_nullable',
      dartName: 'UniqueNullable',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'value',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_nullable_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_nullable__spaceId__value__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'value',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_overlapping',
      dartName: 'UniqueOverlapping',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'first',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'second',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'third',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_overlapping_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_overlapping_first_second',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'first',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'second',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isd.IndexDefinition(
          indexName: 'unique_overlapping_second_third',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'second',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'third',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_set_default_child',
      dartName: 'UniqueSetDefaultChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
          columnDefault: '\'550e8400-e29b-41d4-a716-446655440000\'',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_set_default_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_set_default_child_fk_1',
          columns: ['parentId'],
          referenceTable: 'town',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setDefault,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_set_default_child__parentId__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'parentId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isd.IndexDefinition(
          indexName: 'unique_set_default_child_name',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_set_null_child',
      dartName: 'UniqueSetNullChild',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'name',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'parentId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_set_null_child_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_set_null_child_fk_1',
          columns: ['parentId'],
          referenceTable: 'person',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.setNull,
          matchType: null,
          deferrable: _isd.DeferrableConstraint.initiallyDeferred,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_set_null_child__parentId__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'parentId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'unique_uuid',
      dartName: 'UniqueUuid',
      schema: 'public',
      module: 'serverpod_offline_sync_test',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isd.ColumnDefinition(
          name: 'spaceId',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'value',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isd.ForeignKeyDefinition(
          constraintName: 'unique_uuid_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isd.ForeignKeyAction.noAction,
          onDelete: _isd.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'unique_uuid__spaceId__value__unique_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'spaceId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'value',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    ..._i2ap9bqs.Protocol() is _isd.DatabaseSerializationManager
        ? (_i2ap9bqs.Protocol() as _isd.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ilb4pipw.Address) {
      return _ilb4pipw.Address.fromJson(data) as T;
    }
    if (t == _ior3absd.City) {
      return _ior3absd.City.fromJson(data) as T;
    }
    if (t == _i6pnc270.Company) {
      return _i6pnc270.Company.fromJson(data) as T;
    }
    if (t == _ivwxm81w.FkChainCascadeMiddle) {
      return _ivwxm81w.FkChainCascadeMiddle.fromJson(data) as T;
    }
    if (t == _ih0wcufc.FkChainMiddleCascadeChild) {
      return _ih0wcufc.FkChainMiddleCascadeChild.fromJson(data) as T;
    }
    if (t == _ifjezkfx.FkChainMiddleSetNullChild) {
      return _ifjezkfx.FkChainMiddleSetNullChild.fromJson(data) as T;
    }
    if (t == _i4k28i3g.FkChainRestrictBlocker) {
      return _i4k28i3g.FkChainRestrictBlocker.fromJson(data) as T;
    }
    if (t == _ifk56fcw.FkChainRoot) {
      return _ifk56fcw.FkChainRoot.fromJson(data) as T;
    }
    if (t == _ideurard.FkChainSetNullCascadeChild) {
      return _ideurard.FkChainSetNullCascadeChild.fromJson(data) as T;
    }
    if (t == _icv70ksq.FkChainSetNullMiddle) {
      return _icv70ksq.FkChainSetNullMiddle.fromJson(data) as T;
    }
    if (t == _ix62gjf0.FkChainSetNullRestrictChild) {
      return _ix62gjf0.FkChainSetNullRestrictChild.fromJson(data) as T;
    }
    if (t == _ihkyqxiw.FkChainSetNullSetNullChild) {
      return _ihkyqxiw.FkChainSetNullSetNullChild.fromJson(data) as T;
    }
    if (t == _ipm9mn6m.LocalSpaceLinks) {
      return _ipm9mn6m.LocalSpaceLinks.fromJson(data) as T;
    }
    if (t == _irjtvpke.Organization) {
      return _irjtvpke.Organization.fromJson(data) as T;
    }
    if (t == _iensfz4m.Person) {
      return _iensfz4m.Person.fromJson(data) as T;
    }
    if (t == _ivx9jyda.RequiredCascadeChild) {
      return _ivx9jyda.RequiredCascadeChild.fromJson(data) as T;
    }
    if (t == _itlfbi2f.RequiredNoActionChild) {
      return _itlfbi2f.RequiredNoActionChild.fromJson(data) as T;
    }
    if (t == _isrf0aof.RestrictChild) {
      return _isrf0aof.RestrictChild.fromJson(data) as T;
    }
    if (t == _ix6xayzv.SyncDocument) {
      return _ix6xayzv.SyncDocument.fromJson(data) as T;
    }
    if (t == _iytblq2r.Town) {
      return _iytblq2r.Town.fromJson(data) as T;
    }
    if (t == _iwxwszsz.Types) {
      return _iwxwszsz.Types.fromJson(data) as T;
    }
    if (t == _ire5m5mj.TypesEnum) {
      return _ire5m5mj.TypesEnum.fromJson(data) as T;
    }
    if (t == _ivpwn84u.Unique) {
      return _ivpwn84u.Unique.fromJson(data) as T;
    }
    if (t == _ixnh46zn.UniqueCascadeChild) {
      return _ixnh46zn.UniqueCascadeChild.fromJson(data) as T;
    }
    if (t == _i0zcsmnb.UniqueCascadeReference) {
      return _i0zcsmnb.UniqueCascadeReference.fromJson(data) as T;
    }
    if (t == _iv4klbbv.UniqueComposite) {
      return _iv4klbbv.UniqueComposite.fromJson(data) as T;
    }
    if (t == _ixfoa5hm.UniqueDiscriminator) {
      return _ixfoa5hm.UniqueDiscriminator.fromJson(data) as T;
    }
    if (t == _i5m48tdh.UniqueFkPair) {
      return _i5m48tdh.UniqueFkPair.fromJson(data) as T;
    }
    if (t == _iokqgjqx.UniqueMixedFk) {
      return _iokqgjqx.UniqueMixedFk.fromJson(data) as T;
    }
    if (t == _i91ey4jd.UniqueNoRelease) {
      return _i91ey4jd.UniqueNoRelease.fromJson(data) as T;
    }
    if (t == _idc55xas.UniqueNullable) {
      return _idc55xas.UniqueNullable.fromJson(data) as T;
    }
    if (t == _ippyxdoe.UniqueOverlapping) {
      return _ippyxdoe.UniqueOverlapping.fromJson(data) as T;
    }
    if (t == _imetod6b.UniqueSetDefaultChild) {
      return _imetod6b.UniqueSetDefaultChild.fromJson(data) as T;
    }
    if (t == _iy3qfphx.UniqueSetNullChild) {
      return _iy3qfphx.UniqueSetNullChild.fromJson(data) as T;
    }
    if (t == _i5jtfsbn.UniqueUuid) {
      return _i5jtfsbn.UniqueUuid.fromJson(data) as T;
    }
    if (t == _isc.getType<_ilb4pipw.Address?>()) {
      return (data != null ? _ilb4pipw.Address.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ior3absd.City?>()) {
      return (data != null ? _ior3absd.City.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i6pnc270.Company?>()) {
      return (data != null ? _i6pnc270.Company.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivwxm81w.FkChainCascadeMiddle?>()) {
      return (data != null
              ? _ivwxm81w.FkChainCascadeMiddle.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ih0wcufc.FkChainMiddleCascadeChild?>()) {
      return (data != null
              ? _ih0wcufc.FkChainMiddleCascadeChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ifjezkfx.FkChainMiddleSetNullChild?>()) {
      return (data != null
              ? _ifjezkfx.FkChainMiddleSetNullChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i4k28i3g.FkChainRestrictBlocker?>()) {
      return (data != null
              ? _i4k28i3g.FkChainRestrictBlocker.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ifk56fcw.FkChainRoot?>()) {
      return (data != null ? _ifk56fcw.FkChainRoot.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ideurard.FkChainSetNullCascadeChild?>()) {
      return (data != null
              ? _ideurard.FkChainSetNullCascadeChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_icv70ksq.FkChainSetNullMiddle?>()) {
      return (data != null
              ? _icv70ksq.FkChainSetNullMiddle.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ix62gjf0.FkChainSetNullRestrictChild?>()) {
      return (data != null
              ? _ix62gjf0.FkChainSetNullRestrictChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ihkyqxiw.FkChainSetNullSetNullChild?>()) {
      return (data != null
              ? _ihkyqxiw.FkChainSetNullSetNullChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ipm9mn6m.LocalSpaceLinks?>()) {
      return (data != null ? _ipm9mn6m.LocalSpaceLinks.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irjtvpke.Organization?>()) {
      return (data != null ? _irjtvpke.Organization.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iensfz4m.Person?>()) {
      return (data != null ? _iensfz4m.Person.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivx9jyda.RequiredCascadeChild?>()) {
      return (data != null
              ? _ivx9jyda.RequiredCascadeChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_itlfbi2f.RequiredNoActionChild?>()) {
      return (data != null
              ? _itlfbi2f.RequiredNoActionChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_isrf0aof.RestrictChild?>()) {
      return (data != null ? _isrf0aof.RestrictChild.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ix6xayzv.SyncDocument?>()) {
      return (data != null ? _ix6xayzv.SyncDocument.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iytblq2r.Town?>()) {
      return (data != null ? _iytblq2r.Town.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwxwszsz.Types?>()) {
      return (data != null ? _iwxwszsz.Types.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ire5m5mj.TypesEnum?>()) {
      return (data != null ? _ire5m5mj.TypesEnum.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivpwn84u.Unique?>()) {
      return (data != null ? _ivpwn84u.Unique.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixnh46zn.UniqueCascadeChild?>()) {
      return (data != null ? _ixnh46zn.UniqueCascadeChild.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0zcsmnb.UniqueCascadeReference?>()) {
      return (data != null
              ? _i0zcsmnb.UniqueCascadeReference.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iv4klbbv.UniqueComposite?>()) {
      return (data != null ? _iv4klbbv.UniqueComposite.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ixfoa5hm.UniqueDiscriminator?>()) {
      return (data != null
              ? _ixfoa5hm.UniqueDiscriminator.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i5m48tdh.UniqueFkPair?>()) {
      return (data != null ? _i5m48tdh.UniqueFkPair.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iokqgjqx.UniqueMixedFk?>()) {
      return (data != null ? _iokqgjqx.UniqueMixedFk.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i91ey4jd.UniqueNoRelease?>()) {
      return (data != null ? _i91ey4jd.UniqueNoRelease.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_idc55xas.UniqueNullable?>()) {
      return (data != null ? _idc55xas.UniqueNullable.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ippyxdoe.UniqueOverlapping?>()) {
      return (data != null ? _ippyxdoe.UniqueOverlapping.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_imetod6b.UniqueSetDefaultChild?>()) {
      return (data != null
              ? _imetod6b.UniqueSetDefaultChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iy3qfphx.UniqueSetNullChild?>()) {
      return (data != null ? _iy3qfphx.UniqueSetNullChild.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5jtfsbn.UniqueUuid?>()) {
      return (data != null ? _i5jtfsbn.UniqueUuid.fromJson(data) : null) as T;
    }
    if (t == List<_iensfz4m.Person>) {
      return (data as List)
              .map((e) => deserialize<_iensfz4m.Person>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iensfz4m.Person>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iensfz4m.Person>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_irjtvpke.Organization>) {
      return (data as List)
              .map((e) => deserialize<_irjtvpke.Organization>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_irjtvpke.Organization>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_irjtvpke.Organization>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == _isc.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<dynamic>) {
      return (data as List).map((e) => deserialize<dynamic>(e)).toList() as T;
    }
    if (t == dynamic) {
      return deserializeDynamicFieldValue(data) as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ilb4pipw.Address => 'Address',
      _ior3absd.City => 'City',
      _i6pnc270.Company => 'Company',
      _ivwxm81w.FkChainCascadeMiddle => 'FkChainCascadeMiddle',
      _ih0wcufc.FkChainMiddleCascadeChild => 'FkChainMiddleCascadeChild',
      _ifjezkfx.FkChainMiddleSetNullChild => 'FkChainMiddleSetNullChild',
      _i4k28i3g.FkChainRestrictBlocker => 'FkChainRestrictBlocker',
      _ifk56fcw.FkChainRoot => 'FkChainRoot',
      _ideurard.FkChainSetNullCascadeChild => 'FkChainSetNullCascadeChild',
      _icv70ksq.FkChainSetNullMiddle => 'FkChainSetNullMiddle',
      _ix62gjf0.FkChainSetNullRestrictChild => 'FkChainSetNullRestrictChild',
      _ihkyqxiw.FkChainSetNullSetNullChild => 'FkChainSetNullSetNullChild',
      _ipm9mn6m.LocalSpaceLinks => 'LocalSpaceLinks',
      _irjtvpke.Organization => 'Organization',
      _iensfz4m.Person => 'Person',
      _ivx9jyda.RequiredCascadeChild => 'RequiredCascadeChild',
      _itlfbi2f.RequiredNoActionChild => 'RequiredNoActionChild',
      _isrf0aof.RestrictChild => 'RestrictChild',
      _ix6xayzv.SyncDocument => 'SyncDocument',
      _iytblq2r.Town => 'Town',
      _iwxwszsz.Types => 'Types',
      _ire5m5mj.TypesEnum => 'TypesEnum',
      _ivpwn84u.Unique => 'Unique',
      _ixnh46zn.UniqueCascadeChild => 'UniqueCascadeChild',
      _i0zcsmnb.UniqueCascadeReference => 'UniqueCascadeReference',
      _iv4klbbv.UniqueComposite => 'UniqueComposite',
      _ixfoa5hm.UniqueDiscriminator => 'UniqueDiscriminator',
      _i5m48tdh.UniqueFkPair => 'UniqueFkPair',
      _iokqgjqx.UniqueMixedFk => 'UniqueMixedFk',
      _i91ey4jd.UniqueNoRelease => 'UniqueNoRelease',
      _idc55xas.UniqueNullable => 'UniqueNullable',
      _ippyxdoe.UniqueOverlapping => 'UniqueOverlapping',
      _imetod6b.UniqueSetDefaultChild => 'UniqueSetDefaultChild',
      _iy3qfphx.UniqueSetNullChild => 'UniqueSetNullChild',
      _i5jtfsbn.UniqueUuid => 'UniqueUuid',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'serverpod_offline_sync_test.',
        '',
      );
    }

    switch (data) {
      case _ilb4pipw.Address():
        return 'Address';
      case _ior3absd.City():
        return 'City';
      case _i6pnc270.Company():
        return 'Company';
      case _ivwxm81w.FkChainCascadeMiddle():
        return 'FkChainCascadeMiddle';
      case _ih0wcufc.FkChainMiddleCascadeChild():
        return 'FkChainMiddleCascadeChild';
      case _ifjezkfx.FkChainMiddleSetNullChild():
        return 'FkChainMiddleSetNullChild';
      case _i4k28i3g.FkChainRestrictBlocker():
        return 'FkChainRestrictBlocker';
      case _ifk56fcw.FkChainRoot():
        return 'FkChainRoot';
      case _ideurard.FkChainSetNullCascadeChild():
        return 'FkChainSetNullCascadeChild';
      case _icv70ksq.FkChainSetNullMiddle():
        return 'FkChainSetNullMiddle';
      case _ix62gjf0.FkChainSetNullRestrictChild():
        return 'FkChainSetNullRestrictChild';
      case _ihkyqxiw.FkChainSetNullSetNullChild():
        return 'FkChainSetNullSetNullChild';
      case _ipm9mn6m.LocalSpaceLinks():
        return 'LocalSpaceLinks';
      case _irjtvpke.Organization():
        return 'Organization';
      case _iensfz4m.Person():
        return 'Person';
      case _ivx9jyda.RequiredCascadeChild():
        return 'RequiredCascadeChild';
      case _itlfbi2f.RequiredNoActionChild():
        return 'RequiredNoActionChild';
      case _isrf0aof.RestrictChild():
        return 'RestrictChild';
      case _ix6xayzv.SyncDocument():
        return 'SyncDocument';
      case _iytblq2r.Town():
        return 'Town';
      case _iwxwszsz.Types():
        return 'Types';
      case _ire5m5mj.TypesEnum():
        return 'TypesEnum';
      case _ivpwn84u.Unique():
        return 'Unique';
      case _ixnh46zn.UniqueCascadeChild():
        return 'UniqueCascadeChild';
      case _i0zcsmnb.UniqueCascadeReference():
        return 'UniqueCascadeReference';
      case _iv4klbbv.UniqueComposite():
        return 'UniqueComposite';
      case _ixfoa5hm.UniqueDiscriminator():
        return 'UniqueDiscriminator';
      case _i5m48tdh.UniqueFkPair():
        return 'UniqueFkPair';
      case _iokqgjqx.UniqueMixedFk():
        return 'UniqueMixedFk';
      case _i91ey4jd.UniqueNoRelease():
        return 'UniqueNoRelease';
      case _idc55xas.UniqueNullable():
        return 'UniqueNullable';
      case _ippyxdoe.UniqueOverlapping():
        return 'UniqueOverlapping';
      case _imetod6b.UniqueSetDefaultChild():
        return 'UniqueSetDefaultChild';
      case _iy3qfphx.UniqueSetNullChild():
        return 'UniqueSetNullChild';
      case _i5jtfsbn.UniqueUuid():
        return 'UniqueUuid';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _ipulbpi2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_offline_sync.$className';
    }
    className = _i2ap9bqs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_offline_sync_test_shared.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Address') {
      return deserialize<_ilb4pipw.Address>(data['data']);
    }
    if (dataClassName == 'City') {
      return deserialize<_ior3absd.City>(data['data']);
    }
    if (dataClassName == 'Company') {
      return deserialize<_i6pnc270.Company>(data['data']);
    }
    if (dataClassName == 'FkChainCascadeMiddle') {
      return deserialize<_ivwxm81w.FkChainCascadeMiddle>(data['data']);
    }
    if (dataClassName == 'FkChainMiddleCascadeChild') {
      return deserialize<_ih0wcufc.FkChainMiddleCascadeChild>(data['data']);
    }
    if (dataClassName == 'FkChainMiddleSetNullChild') {
      return deserialize<_ifjezkfx.FkChainMiddleSetNullChild>(data['data']);
    }
    if (dataClassName == 'FkChainRestrictBlocker') {
      return deserialize<_i4k28i3g.FkChainRestrictBlocker>(data['data']);
    }
    if (dataClassName == 'FkChainRoot') {
      return deserialize<_ifk56fcw.FkChainRoot>(data['data']);
    }
    if (dataClassName == 'FkChainSetNullCascadeChild') {
      return deserialize<_ideurard.FkChainSetNullCascadeChild>(data['data']);
    }
    if (dataClassName == 'FkChainSetNullMiddle') {
      return deserialize<_icv70ksq.FkChainSetNullMiddle>(data['data']);
    }
    if (dataClassName == 'FkChainSetNullRestrictChild') {
      return deserialize<_ix62gjf0.FkChainSetNullRestrictChild>(data['data']);
    }
    if (dataClassName == 'FkChainSetNullSetNullChild') {
      return deserialize<_ihkyqxiw.FkChainSetNullSetNullChild>(data['data']);
    }
    if (dataClassName == 'LocalSpaceLinks') {
      return deserialize<_ipm9mn6m.LocalSpaceLinks>(data['data']);
    }
    if (dataClassName == 'Organization') {
      return deserialize<_irjtvpke.Organization>(data['data']);
    }
    if (dataClassName == 'Person') {
      return deserialize<_iensfz4m.Person>(data['data']);
    }
    if (dataClassName == 'RequiredCascadeChild') {
      return deserialize<_ivx9jyda.RequiredCascadeChild>(data['data']);
    }
    if (dataClassName == 'RequiredNoActionChild') {
      return deserialize<_itlfbi2f.RequiredNoActionChild>(data['data']);
    }
    if (dataClassName == 'RestrictChild') {
      return deserialize<_isrf0aof.RestrictChild>(data['data']);
    }
    if (dataClassName == 'SyncDocument') {
      return deserialize<_ix6xayzv.SyncDocument>(data['data']);
    }
    if (dataClassName == 'Town') {
      return deserialize<_iytblq2r.Town>(data['data']);
    }
    if (dataClassName == 'Types') {
      return deserialize<_iwxwszsz.Types>(data['data']);
    }
    if (dataClassName == 'TypesEnum') {
      return deserialize<_ire5m5mj.TypesEnum>(data['data']);
    }
    if (dataClassName == 'Unique') {
      return deserialize<_ivpwn84u.Unique>(data['data']);
    }
    if (dataClassName == 'UniqueCascadeChild') {
      return deserialize<_ixnh46zn.UniqueCascadeChild>(data['data']);
    }
    if (dataClassName == 'UniqueCascadeReference') {
      return deserialize<_i0zcsmnb.UniqueCascadeReference>(data['data']);
    }
    if (dataClassName == 'UniqueComposite') {
      return deserialize<_iv4klbbv.UniqueComposite>(data['data']);
    }
    if (dataClassName == 'UniqueDiscriminator') {
      return deserialize<_ixfoa5hm.UniqueDiscriminator>(data['data']);
    }
    if (dataClassName == 'UniqueFkPair') {
      return deserialize<_i5m48tdh.UniqueFkPair>(data['data']);
    }
    if (dataClassName == 'UniqueMixedFk') {
      return deserialize<_iokqgjqx.UniqueMixedFk>(data['data']);
    }
    if (dataClassName == 'UniqueNoRelease') {
      return deserialize<_i91ey4jd.UniqueNoRelease>(data['data']);
    }
    if (dataClassName == 'UniqueNullable') {
      return deserialize<_idc55xas.UniqueNullable>(data['data']);
    }
    if (dataClassName == 'UniqueOverlapping') {
      return deserialize<_ippyxdoe.UniqueOverlapping>(data['data']);
    }
    if (dataClassName == 'UniqueSetDefaultChild') {
      return deserialize<_imetod6b.UniqueSetDefaultChild>(data['data']);
    }
    if (dataClassName == 'UniqueSetNullChild') {
      return deserialize<_iy3qfphx.UniqueSetNullChild>(data['data']);
    }
    if (dataClassName == 'UniqueUuid') {
      return deserialize<_i5jtfsbn.UniqueUuid>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod_offline_sync.')) {
      return _ipulbpi2.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(23),
      });
    }
    if (dataClassName.startsWith('serverpod_offline_sync_test_shared.')) {
      return _i2ap9bqs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(35),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iacc.Protocol().registerHostProtocol('serverpod_offline_sync_test', this);
    _ipulbpi2.Protocol().registerHostProtocol(
      'serverpod_offline_sync_test',
      this,
    );
    _i2ap9bqs.Protocol().registerHostProtocol(
      'serverpod_offline_sync_test',
      this,
    );
  }

  @override
  _isd.Table? getTableForType(Type t) {
    {
      var protocol = _iacc.Protocol();
      var table = protocol is _isd.DatabaseSerializationManager
          ? (protocol as _isd.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    {
      var protocol = _ipulbpi2.Protocol();
      var table = protocol is _isd.DatabaseSerializationManager
          ? (protocol as _isd.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    {
      var protocol = _i2ap9bqs.Protocol();
      var table = protocol is _isd.DatabaseSerializationManager
          ? (protocol as _isd.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ilb4pipw.Address:
        return _ilb4pipw.Address.t;
      case _ior3absd.City:
        return _ior3absd.City.t;
      case _i6pnc270.Company:
        return _i6pnc270.Company.t;
      case _ivwxm81w.FkChainCascadeMiddle:
        return _ivwxm81w.FkChainCascadeMiddle.t;
      case _ih0wcufc.FkChainMiddleCascadeChild:
        return _ih0wcufc.FkChainMiddleCascadeChild.t;
      case _ifjezkfx.FkChainMiddleSetNullChild:
        return _ifjezkfx.FkChainMiddleSetNullChild.t;
      case _i4k28i3g.FkChainRestrictBlocker:
        return _i4k28i3g.FkChainRestrictBlocker.t;
      case _ifk56fcw.FkChainRoot:
        return _ifk56fcw.FkChainRoot.t;
      case _ideurard.FkChainSetNullCascadeChild:
        return _ideurard.FkChainSetNullCascadeChild.t;
      case _icv70ksq.FkChainSetNullMiddle:
        return _icv70ksq.FkChainSetNullMiddle.t;
      case _ix62gjf0.FkChainSetNullRestrictChild:
        return _ix62gjf0.FkChainSetNullRestrictChild.t;
      case _ihkyqxiw.FkChainSetNullSetNullChild:
        return _ihkyqxiw.FkChainSetNullSetNullChild.t;
      case _ipm9mn6m.LocalSpaceLinks:
        return _ipm9mn6m.LocalSpaceLinks.t;
      case _irjtvpke.Organization:
        return _irjtvpke.Organization.t;
      case _iensfz4m.Person:
        return _iensfz4m.Person.t;
      case _ivx9jyda.RequiredCascadeChild:
        return _ivx9jyda.RequiredCascadeChild.t;
      case _itlfbi2f.RequiredNoActionChild:
        return _itlfbi2f.RequiredNoActionChild.t;
      case _isrf0aof.RestrictChild:
        return _isrf0aof.RestrictChild.t;
      case _iytblq2r.Town:
        return _iytblq2r.Town.t;
      case _iwxwszsz.Types:
        return _iwxwszsz.Types.t;
      case _ivpwn84u.Unique:
        return _ivpwn84u.Unique.t;
      case _ixnh46zn.UniqueCascadeChild:
        return _ixnh46zn.UniqueCascadeChild.t;
      case _i0zcsmnb.UniqueCascadeReference:
        return _i0zcsmnb.UniqueCascadeReference.t;
      case _iv4klbbv.UniqueComposite:
        return _iv4klbbv.UniqueComposite.t;
      case _ixfoa5hm.UniqueDiscriminator:
        return _ixfoa5hm.UniqueDiscriminator.t;
      case _i5m48tdh.UniqueFkPair:
        return _i5m48tdh.UniqueFkPair.t;
      case _iokqgjqx.UniqueMixedFk:
        return _iokqgjqx.UniqueMixedFk.t;
      case _i91ey4jd.UniqueNoRelease:
        return _i91ey4jd.UniqueNoRelease.t;
      case _idc55xas.UniqueNullable:
        return _idc55xas.UniqueNullable.t;
      case _ippyxdoe.UniqueOverlapping:
        return _ippyxdoe.UniqueOverlapping.t;
      case _imetod6b.UniqueSetDefaultChild:
        return _imetod6b.UniqueSetDefaultChild.t;
      case _iy3qfphx.UniqueSetNullChild:
        return _iy3qfphx.UniqueSetNullChild.t;
      case _i5jtfsbn.UniqueUuid:
        return _i5jtfsbn.UniqueUuid.t;
    }
    return null;
  }

  @override
  List<_isd.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isd.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'serverpod_offline_sync_test';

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
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _ipulbpi2.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
