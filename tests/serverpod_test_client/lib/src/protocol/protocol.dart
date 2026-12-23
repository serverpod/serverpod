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
import 'dart:typed_data' as _idt;

import 'package:serverpod_auth_client/serverpod_auth_client.dart' as _i312scxx;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_test_client/src/protocol/inheritance/polymorphism/parent.dart'
    as _itefpq8v;
import 'package:serverpod_test_client/src/protocol/simple_data.dart'
    as _i68e2f8e;
import 'package:serverpod_test_client/src/protocol/test_enum.dart' as _ih5exyov;
import 'package:serverpod_test_client/src/protocol/types.dart' as _izst1ldh;
import 'package:serverpod_test_module_client/serverpod_test_module_client.dart'
    as _i89s5423;
import 'package:serverpod_test_shared/serverpod_test_shared.dart' as _ilwf0zl1;
import 'package:serverpod_test_shared_module_client/serverpod_test_shared_module_client.dart'
    as _iyerxm0e;

import 'by_index_enum_with_name_value.dart' as _ihs9bjzx;
import 'by_name_enum_with_name_value.dart' as _iwdug2n0;
import 'changed_id_type/many_to_many/course.dart' as _ik6ri27s;
import 'changed_id_type/many_to_many/enrollment.dart' as _icdgc05t;
import 'changed_id_type/many_to_many/student.dart' as _ibrjea6w;
import 'changed_id_type/nested_one_to_many/arena.dart' as _isj7c5mo;
import 'changed_id_type/nested_one_to_many/player.dart' as _ivdpnfmj;
import 'changed_id_type/nested_one_to_many/team.dart' as _ivehlt2f;
import 'changed_id_type/one_to_many/comment.dart' as _i3jtpxta;
import 'changed_id_type/one_to_many/customer.dart' as _iimgofmw;
import 'changed_id_type/one_to_many/order.dart' as _iywnby31;
import 'changed_id_type/one_to_one/address.dart' as _ifwqt4rb;
import 'changed_id_type/one_to_one/citizen.dart' as _idhvg1zk;
import 'changed_id_type/one_to_one/company.dart' as _i5vwm04a;
import 'changed_id_type/one_to_one/town.dart' as _iu7osokh;
import 'changed_id_type/self.dart' as _ixc9sah8;
import 'custom_ids/custom_id_related.dart' as _i0xynk61;
import 'custom_ids/date_time_id_default_model.dart' as _ifrvxa90;
import 'custom_ids/date_time_id_default_persist.dart' as _ihp4odw2;
import 'custom_ids/date_time_id_model.dart' as _iczrutgt;
import 'custom_ids/duration_id_model.dart' as _ipaqbs0q;
import 'custom_ids/int_id_model.dart' as _irx335o3;
import 'custom_ids/string_id_base.dart' as _i9zz7sfv;
import 'custom_ids/string_id_model.dart' as _izy2ul2j;
import 'custom_ids/uuid_id_model.dart' as _iqx2n66g;
import 'defaults/bigint/bigint_default.dart' as _icrmubzc;
import 'defaults/bigint/bigint_default_mix.dart' as _i1xsun18;
import 'defaults/bigint/bigint_default_model.dart' as _i332rqur;
import 'defaults/bigint/bigint_default_persist.dart' as _ia4nw21o;
import 'defaults/boolean/bool_default.dart' as _ilirabmz;
import 'defaults/boolean/bool_default_mix.dart' as _iwhzartq;
import 'defaults/boolean/bool_default_model.dart' as _izvr7tnf;
import 'defaults/boolean/bool_default_persist.dart' as _i135uugo;
import 'defaults/datetime/datetime_default.dart' as _iro0mlkq;
import 'defaults/datetime/datetime_default_mix.dart' as _igjm2894;
import 'defaults/datetime/datetime_default_model.dart' as _ivkcoq83;
import 'defaults/datetime/datetime_default_persist.dart' as _iaqar0o9;
import 'defaults/double/double_default.dart' as _izu05ym4;
import 'defaults/double/double_default_mix.dart' as _iou6kksr;
import 'defaults/double/double_default_model.dart' as _i9xv7g6i;
import 'defaults/double/double_default_persist.dart' as _iynhhcdw;
import 'defaults/duration/duration_default.dart' as _ixvw8l6s;
import 'defaults/duration/duration_default_mix.dart' as _ialx1ytx;
import 'defaults/duration/duration_default_model.dart' as _i5aouk9m;
import 'defaults/duration/duration_default_persist.dart' as _ij5e1q2b;
import 'defaults/enum/enum_default.dart' as _ihqxpva2;
import 'defaults/enum/enum_default_mix.dart' as _iyezrrxn;
import 'defaults/enum/enum_default_model.dart' as _iw4wb1ju;
import 'defaults/enum/enum_default_persist.dart' as _i0p9yn0v;
import 'defaults/enum/enums/by_index_enum.dart' as _i4ekvn16;
import 'defaults/enum/enums/by_name_enum.dart' as _ihrgmscf;
import 'defaults/enum/enums/default_value_enum.dart' as _iirkfcfb;
import 'defaults/exception/default_exception.dart' as _iv40kyzq;
import 'defaults/integer/int_default.dart' as _i8t3u1nx;
import 'defaults/integer/int_default_mix.dart' as _iummzlp0;
import 'defaults/integer/int_default_model.dart' as _i4rypx08;
import 'defaults/integer/int_default_persist.dart' as _imhmhhwa;
import 'defaults/string/string_default.dart' as _i4d8z6ds;
import 'defaults/string/string_default_mix.dart' as _iu6k5fkj;
import 'defaults/string/string_default_model.dart' as _ihmqo6od;
import 'defaults/string/string_default_persist.dart' as _ih6giyf6;
import 'defaults/uri/uri_default.dart' as _i2y701qf;
import 'defaults/uri/uri_default_mix.dart' as _iib8h1yl;
import 'defaults/uri/uri_default_model.dart' as _i1to0y5o;
import 'defaults/uri/uri_default_persist.dart' as _isi15w9f;
import 'defaults/uuid/uuid_default.dart' as _ihsadwhl;
import 'defaults/uuid/uuid_default_mix.dart' as _ignwr848;
import 'defaults/uuid/uuid_default_model.dart' as _i15gwzho;
import 'defaults/uuid/uuid_default_persist.dart' as _i2v866bf;
import 'deferrable/deferrable_relation_initially_deferred.dart' as _io8dlrxh;
import 'deferrable/deferrable_relation_initially_immediate.dart' as _inmfeda2;
import 'deferrable/deferrable_relation_parent.dart' as _izxfibiy;
import 'empty_model/empty_model.dart' as _i9l9xrkt;
import 'empty_model/empty_model_relation_item.dart' as _ikufh0vd;
import 'empty_model/empty_model_with_table.dart' as _iw4y4x6s;
import 'empty_model/relation_empy_model.dart' as _iy7bezig;
import 'exception_detail.dart' as _i1vx2qjs;
import 'exception_with_data.dart' as _is77lrdb;
import 'exception_with_model_list.dart' as _ihvnwbvd;
import 'explicit_column_name/inheritance/child_class_explicit_column.dart'
    as _ikh95zxc;
import 'explicit_column_name/inheritance/non_table_parent_class.dart'
    as _i1y2idkw;
import 'explicit_column_name/modified_column_name.dart' as _i7hqkfn7;
import 'explicit_column_name/relations/one_to_many/department.dart'
    as _ix2lcsu0;
import 'explicit_column_name/relations/one_to_many/employee.dart' as _ixlcmx78;
import 'explicit_column_name/relations/one_to_one/contractor.dart' as _iw4adtsk;
import 'explicit_column_name/relations/one_to_one/service.dart' as _i83a3u3u;
import 'explicit_column_name/table_with_explicit_column_names.dart'
    as _iox92era;
import 'immutable/immutable_child_object.dart' as _isas41s9;
import 'immutable/immutable_child_object_with_no_additional_fields.dart'
    as _i8ali8rk;
import 'immutable/immutable_object.dart' as _ib4436rb;
import 'immutable/immutable_object_with_immutable_object.dart' as _i5o8gk0d;
import 'immutable/immutable_object_with_list.dart' as _ifcovr71;
import 'immutable/immutable_object_with_map.dart' as _i7chvx7t;
import 'immutable/immutable_object_with_multiple_fields.dart' as _ijpel12b;
import 'immutable/immutable_object_with_no_fields.dart' as _im6ib46o;
import 'immutable/immutable_object_with_record.dart' as _iz0jdatm;
import 'immutable/immutable_object_with_table.dart' as _ij73d01s;
import 'immutable/immutable_object_with_twenty_fields.dart' as _i6bj8wy3;
import 'inheritance/child_class.dart' as _ix35kamj;
import 'inheritance/child_with_default.dart' as _ibdvdtnv;
import 'inheritance/child_without_id.dart' as _i57yjwwl;
import 'inheritance/exception/base_app_exception.dart' as _iw7pve41;
import 'inheritance/exception/extended_app_exception.dart' as _i4ydso50;
import 'inheritance/exception/sealed_app_exception.dart' as _iaxkp5y4;
import 'inheritance/grandparent_class.dart' as _i5sz4l10;
import 'inheritance/grandparent_with_id.dart' as _iolet7jc;
import 'inheritance/list_relation_of_child/base_entity.dart' as _i9odpwsh;
import 'inheritance/list_relation_of_child/child_entity.dart' as _i2aipqpt;
import 'inheritance/list_relation_of_child/parent_entity.dart' as _ir6jlp3k;
import 'inheritance/parent_class.dart' as _io7upog0;
import 'inheritance/parent_non_server_only.dart' as _igefthms;
import 'inheritance/parent_with_default.dart' as _iitvxe69;
import 'inheritance/parent_without_id.dart' as _ijexcijb;
import 'inheritance/polymorphism/child.dart' as _i11uofdz;
import 'inheritance/polymorphism/container.dart' as _iqb6eppn;
import 'inheritance/polymorphism/container_module.dart' as _iw07om20;
import 'inheritance/polymorphism/grandchild.dart' as _ipndfib1;
import 'inheritance/polymorphism/other.dart' as _icfkf6u0;
import 'inheritance/polymorphism/parent.dart' as _i5oq3fsk;
import 'inheritance/polymorphism/unrelated.dart' as _ih2dgm3r;
import 'inheritance/sealed_list_item.dart' as _i620t4p6;
import 'inheritance/sealed_list_parent.dart' as _iot07lpq;
import 'inheritance/sealed_parent.dart' as _ij7m744x;
import 'inheritance/sealed_parent_nullable_field.dart' as _iwv9x21d;
import 'long_identifiers/deep_includes/city_with_long_table_name.dart'
    as _iycanyn2;
import 'long_identifiers/deep_includes/organization_with_long_table_name.dart'
    as _ifbzwpkm;
import 'long_identifiers/deep_includes/person_with_long_table_name.dart'
    as _iy2gklrg;
import 'long_identifiers/max_field_name.dart' as _i37b4f1x;
import 'long_identifiers/models_with_relations/long_implicit_id_field.dart'
    as _ilm8ux21;
import 'long_identifiers/models_with_relations/long_implicit_id_field_collection.dart'
    as _i5zyye9l;
import 'long_identifiers/models_with_relations/relation_to_mutiple_max_field_name.dart'
    as _irdava0x;
import 'long_identifiers/models_with_relations/user_note.dart' as _i14q426c;
import 'long_identifiers/models_with_relations/user_note_collection.dart'
    as _i0cmztzz;
import 'long_identifiers/models_with_relations/user_note_collection_with_a_long_name.dart'
    as _ivgcl1bh;
import 'long_identifiers/models_with_relations/user_note_with_a_long_name.dart'
    as _i7zqea9a;
import 'long_identifiers/multiple_max_field_name.dart' as _ify1vf7h;
import 'models_with_list_relations/city.dart' as _i0i33txy;
import 'models_with_list_relations/organization.dart' as _iffzpgud;
import 'models_with_list_relations/person.dart' as _i9x7ls0c;
import 'models_with_relations/column_alias_collision/bleed_child.dart'
    as _iepu1h7u;
import 'models_with_relations/column_alias_collision/bleed_root.dart'
    as _ipkncx5k;
import 'models_with_relations/fk_relation/fk_relation_company.dart'
    as _icno6wzp;
import 'models_with_relations/fk_relation/fk_relation_employee.dart'
    as _is64bt6d;
import 'models_with_relations/fk_relation/fk_relation_office.dart' as _iu6o6gsh;
import 'models_with_relations/generated_relation_field/generated_relation_company.dart'
    as _ilvqc6dx;
import 'models_with_relations/generated_relation_field/generated_relation_employee.dart'
    as _i3ralext;
import 'models_with_relations/generated_relation_field/generated_relation_office.dart'
    as _isfv2yco;
import 'models_with_relations/many_to_many/course.dart' as _iy2buo88;
import 'models_with_relations/many_to_many/enrollment.dart' as _i8v11x6h;
import 'models_with_relations/many_to_many/student.dart' as _ig5mtn0e;
import 'models_with_relations/module/object_user.dart' as _ian3gu05;
import 'models_with_relations/module/parent_user.dart' as _i1h6ufx7;
import 'models_with_relations/nested_one_to_many/arena.dart' as _ikwieien;
import 'models_with_relations/nested_one_to_many/player.dart' as _ip8wmh4s;
import 'models_with_relations/nested_one_to_many/team.dart' as _ifa5hwxy;
import 'models_with_relations/one_to_many/comment.dart' as _ii7cxuye;
import 'models_with_relations/one_to_many/customer.dart' as _i1nwi4iv;
import 'models_with_relations/one_to_many/implicit/book.dart' as _if51mnnb;
import 'models_with_relations/one_to_many/implicit/chapter.dart' as _itdsc4u0;
import 'models_with_relations/one_to_many/order.dart' as _is5jy3ez;
import 'models_with_relations/one_to_one/address.dart' as _i6uupgbr;
import 'models_with_relations/one_to_one/citizen.dart' as _igeuyxnu;
import 'models_with_relations/one_to_one/company.dart' as _if6srpch;
import 'models_with_relations/one_to_one/town.dart' as _igjnmbwc;
import 'models_with_relations/self_relation/many_to_many/blocking.dart'
    as _ic5jbe8i;
import 'models_with_relations/self_relation/many_to_many/member.dart'
    as _ijj92mp1;
import 'models_with_relations/self_relation/one_to_many/cat.dart' as _ib9keugy;
import 'models_with_relations/self_relation/one_to_one/post.dart' as _iyh1zt5l;
import 'module_datatype.dart' as _ikm3lhvl;
import 'my_feature/models/my_feature_model.dart' as _i6x889hl;
import 'my_trigger_type.dart' as _i47v6vne;
import 'nullability.dart' as _il5sr7xc;
import 'nulls_distinct_data.dart' as _iz2gvrid;
import 'object_field_persist.dart' as _i9ffbppf;
import 'object_field_scopes.dart' as _iahgl0he;
import 'object_with_bit.dart' as _ioxr67zo;
import 'object_with_bytedata.dart' as _iz58zhle;
import 'object_with_custom_class.dart' as _i6zp404a;
import 'object_with_duration.dart' as _ijtijns8;
import 'object_with_dynamic.dart' as _i9hzn3wb;
import 'object_with_enum.dart' as _ip2vqluy;
import 'object_with_enum_enhanced.dart' as _iwdrmoge;
import 'object_with_geography_geometry_collection.dart' as _io7bb4tk;
import 'object_with_geography_line_string.dart' as _icdfatkc;
import 'object_with_geography_point.dart' as _i2wdw9b4;
import 'object_with_geography_polygon.dart' as _ignhorhm;
import 'object_with_half_vector.dart' as _iy6ksgxz;
import 'object_with_index.dart' as _inemzov5;
import 'object_with_jsonb.dart' as _ihyvenpw;
import 'object_with_jsonb_class_level.dart' as _i4p0t2g0;
import 'object_with_maps.dart' as _i26q9u41;
import 'object_with_nullable_custom_class.dart' as _i2qtgitl;
import 'object_with_object.dart' as _i4hr2e9p;
import 'object_with_parent.dart' as _io0t3u2c;
import 'object_with_sealed_class.dart' as _im4j7lpz;
import 'object_with_sealed_exception.dart' as _itdevv9e;
import 'object_with_self_parent.dart' as _ihluvkmz;
import 'object_with_sparse_vector.dart' as _i8t20dyr;
import 'object_with_trgm.dart' as _imx80w87;
import 'object_with_uuid.dart' as _iusk9w05;
import 'object_with_vector.dart' as _itmc4j9i;
import 'record.dart' as _ificmsie;
import 'related_unique_data.dart' as _i2aw39a6;
import 'required/exception_with_required_field.dart' as _iiggggl6;
import 'required/model_with_required_field.dart' as _iv7egjxb;
import 'scopes/scope_none_fields.dart' as _ixhyrkj6;
import 'scopes/scope_server_only_field.dart' as _it7f5mv0;
import 'scopes/scope_server_only_field_child.dart' as _igfnl8bc;
import 'scopes/server_only_class_field.dart' as _izzkyevr;
import 'scopes/serverOnly/default_server_only_class.dart' as _i8lxkh3j;
import 'scopes/serverOnly/default_server_only_enum.dart' as _i96dkulb;
import 'scopes/serverOnly/not_server_only_class.dart' as _ilb1g1z5;
import 'scopes/serverOnly/not_server_only_enum.dart' as _ik117x9c;
import 'server_only_default.dart' as _iy81tiee;
import 'session_auth_info.dart' as _iz7kinop;
import 'shared_model_container.dart' as _icmi6q0i;
import 'shared_model_subclass.dart' as _iu5vt3uc;
import 'simple_data.dart' as _i0zisc0t;
import 'simple_data_list.dart' as _iyexv7xa;
import 'simple_data_map.dart' as _iu6b143l;
import 'simple_data_object.dart' as _ikkvbzqw;
import 'simple_date_time.dart' as _i1duz4kf;
import 'subfolder/model_in_subfolder.dart' as _il2trryf;
import 'test_enum.dart' as _ionapfu9;
import 'test_enum_default_serialization.dart' as _icplrpi3;
import 'test_enum_enhanced.dart' as _it39smib;
import 'test_enum_enhanced_by_name.dart' as _izw460bh;
import 'test_enum_stringified.dart' as _i7liykk2;
import 'types.dart' as _iwxwszsz;
import 'types_list.dart' as _irfb5ten;
import 'types_map.dart' as _i81vljk7;
import 'types_record.dart' as _irmygd7t;
import 'types_set.dart' as _iiutqksg;
import 'types_set_required.dart' as _ir494j8f;
import 'unique_data.dart' as _iufhyrjh;
import 'unique_data_with_non_persist.dart' as _ip8yzqii;
import 'upsert_test_model.dart' as _iwbeyn4p;
export 'by_index_enum_with_name_value.dart';
export 'by_name_enum_with_name_value.dart';
export 'changed_id_type/many_to_many/course.dart';
export 'changed_id_type/many_to_many/enrollment.dart';
export 'changed_id_type/many_to_many/student.dart';
export 'changed_id_type/nested_one_to_many/arena.dart';
export 'changed_id_type/nested_one_to_many/player.dart';
export 'changed_id_type/nested_one_to_many/team.dart';
export 'changed_id_type/one_to_many/comment.dart';
export 'changed_id_type/one_to_many/customer.dart';
export 'changed_id_type/one_to_many/order.dart';
export 'changed_id_type/one_to_one/address.dart';
export 'changed_id_type/one_to_one/citizen.dart';
export 'changed_id_type/one_to_one/company.dart';
export 'changed_id_type/one_to_one/town.dart';
export 'changed_id_type/self.dart';
export 'custom_ids/custom_id_related.dart';
export 'custom_ids/date_time_id_default_model.dart';
export 'custom_ids/date_time_id_default_persist.dart';
export 'custom_ids/date_time_id_model.dart';
export 'custom_ids/duration_id_model.dart';
export 'custom_ids/int_id_model.dart';
export 'custom_ids/string_id_model.dart';
export 'custom_ids/string_id_base.dart';
export 'custom_ids/uuid_id_model.dart';
export 'defaults/bigint/bigint_default.dart';
export 'defaults/bigint/bigint_default_mix.dart';
export 'defaults/bigint/bigint_default_model.dart';
export 'defaults/bigint/bigint_default_persist.dart';
export 'defaults/boolean/bool_default.dart';
export 'defaults/boolean/bool_default_mix.dart';
export 'defaults/boolean/bool_default_model.dart';
export 'defaults/boolean/bool_default_persist.dart';
export 'defaults/datetime/datetime_default.dart';
export 'defaults/datetime/datetime_default_mix.dart';
export 'defaults/datetime/datetime_default_model.dart';
export 'defaults/datetime/datetime_default_persist.dart';
export 'defaults/double/double_default.dart';
export 'defaults/double/double_default_mix.dart';
export 'defaults/double/double_default_model.dart';
export 'defaults/double/double_default_persist.dart';
export 'defaults/duration/duration_default.dart';
export 'defaults/duration/duration_default_mix.dart';
export 'defaults/duration/duration_default_model.dart';
export 'defaults/duration/duration_default_persist.dart';
export 'defaults/enum/enum_default.dart';
export 'defaults/enum/enum_default_mix.dart';
export 'defaults/enum/enum_default_model.dart';
export 'defaults/enum/enum_default_persist.dart';
export 'defaults/enum/enums/by_index_enum.dart';
export 'defaults/enum/enums/by_name_enum.dart';
export 'defaults/enum/enums/default_value_enum.dart';
export 'defaults/exception/default_exception.dart';
export 'defaults/integer/int_default.dart';
export 'defaults/integer/int_default_mix.dart';
export 'defaults/integer/int_default_model.dart';
export 'defaults/integer/int_default_persist.dart';
export 'defaults/string/string_default.dart';
export 'defaults/string/string_default_mix.dart';
export 'defaults/string/string_default_model.dart';
export 'defaults/string/string_default_persist.dart';
export 'defaults/uri/uri_default.dart';
export 'defaults/uri/uri_default_mix.dart';
export 'defaults/uri/uri_default_model.dart';
export 'defaults/uri/uri_default_persist.dart';
export 'defaults/uuid/uuid_default.dart';
export 'defaults/uuid/uuid_default_mix.dart';
export 'defaults/uuid/uuid_default_model.dart';
export 'defaults/uuid/uuid_default_persist.dart';
export 'deferrable/deferrable_relation_initially_deferred.dart';
export 'deferrable/deferrable_relation_initially_immediate.dart';
export 'deferrable/deferrable_relation_parent.dart';
export 'empty_model/empty_model.dart';
export 'empty_model/empty_model_relation_item.dart';
export 'empty_model/empty_model_with_table.dart';
export 'empty_model/relation_empy_model.dart';
export 'exception_detail.dart';
export 'exception_with_data.dart';
export 'exception_with_model_list.dart';
export 'explicit_column_name/inheritance/child_class_explicit_column.dart';
export 'explicit_column_name/inheritance/non_table_parent_class.dart';
export 'explicit_column_name/modified_column_name.dart';
export 'explicit_column_name/relations/one_to_many/department.dart';
export 'explicit_column_name/relations/one_to_many/employee.dart';
export 'explicit_column_name/relations/one_to_one/contractor.dart';
export 'explicit_column_name/relations/one_to_one/service.dart';
export 'explicit_column_name/table_with_explicit_column_names.dart';
export 'immutable/immutable_child_object.dart';
export 'immutable/immutable_child_object_with_no_additional_fields.dart';
export 'immutable/immutable_object.dart';
export 'immutable/immutable_object_with_immutable_object.dart';
export 'immutable/immutable_object_with_list.dart';
export 'immutable/immutable_object_with_map.dart';
export 'immutable/immutable_object_with_multiple_fields.dart';
export 'immutable/immutable_object_with_no_fields.dart';
export 'immutable/immutable_object_with_record.dart';
export 'immutable/immutable_object_with_table.dart';
export 'immutable/immutable_object_with_twenty_fields.dart';
export 'inheritance/child_class.dart';
export 'inheritance/child_with_default.dart';
export 'inheritance/child_without_id.dart';
export 'inheritance/exception/extended_app_exception.dart';
export 'inheritance/exception/base_app_exception.dart';
export 'inheritance/exception/sealed_app_exception.dart';
export 'inheritance/parent_class.dart';
export 'inheritance/grandparent_class.dart';
export 'inheritance/parent_without_id.dart';
export 'inheritance/grandparent_with_id.dart';
export 'inheritance/list_relation_of_child/child_entity.dart';
export 'inheritance/list_relation_of_child/base_entity.dart';
export 'inheritance/list_relation_of_child/parent_entity.dart';
export 'inheritance/parent_non_server_only.dart';
export 'inheritance/parent_with_default.dart';
export 'inheritance/polymorphism/grandchild.dart';
export 'inheritance/polymorphism/child.dart';
export 'inheritance/polymorphism/container.dart';
export 'inheritance/polymorphism/container_module.dart';
export 'inheritance/polymorphism/other.dart';
export 'inheritance/polymorphism/parent.dart';
export 'inheritance/polymorphism/unrelated.dart';
export 'inheritance/sealed_list_item.dart';
export 'inheritance/sealed_list_parent.dart';
export 'inheritance/sealed_no_child.dart';
export 'inheritance/sealed_parent.dart';
export 'inheritance/sealed_parent_nullable_field.dart';
export 'long_identifiers/deep_includes/city_with_long_table_name.dart';
export 'long_identifiers/deep_includes/organization_with_long_table_name.dart';
export 'long_identifiers/deep_includes/person_with_long_table_name.dart';
export 'long_identifiers/max_field_name.dart';
export 'long_identifiers/models_with_relations/long_implicit_id_field.dart';
export 'long_identifiers/models_with_relations/long_implicit_id_field_collection.dart';
export 'long_identifiers/models_with_relations/relation_to_mutiple_max_field_name.dart';
export 'long_identifiers/models_with_relations/user_note.dart';
export 'long_identifiers/models_with_relations/user_note_collection.dart';
export 'long_identifiers/models_with_relations/user_note_collection_with_a_long_name.dart';
export 'long_identifiers/models_with_relations/user_note_with_a_long_name.dart';
export 'long_identifiers/multiple_max_field_name.dart';
export 'models_with_list_relations/city.dart';
export 'models_with_list_relations/organization.dart';
export 'models_with_list_relations/person.dart';
export 'models_with_relations/column_alias_collision/bleed_child.dart';
export 'models_with_relations/column_alias_collision/bleed_root.dart';
export 'models_with_relations/fk_relation/fk_relation_company.dart';
export 'models_with_relations/fk_relation/fk_relation_employee.dart';
export 'models_with_relations/fk_relation/fk_relation_office.dart';
export 'models_with_relations/generated_relation_field/generated_relation_company.dart';
export 'models_with_relations/generated_relation_field/generated_relation_employee.dart';
export 'models_with_relations/generated_relation_field/generated_relation_office.dart';
export 'models_with_relations/many_to_many/course.dart';
export 'models_with_relations/many_to_many/enrollment.dart';
export 'models_with_relations/many_to_many/student.dart';
export 'models_with_relations/module/object_user.dart';
export 'models_with_relations/module/parent_user.dart';
export 'models_with_relations/nested_one_to_many/arena.dart';
export 'models_with_relations/nested_one_to_many/player.dart';
export 'models_with_relations/nested_one_to_many/team.dart';
export 'models_with_relations/one_to_many/comment.dart';
export 'models_with_relations/one_to_many/customer.dart';
export 'models_with_relations/one_to_many/implicit/book.dart';
export 'models_with_relations/one_to_many/implicit/chapter.dart';
export 'models_with_relations/one_to_many/order.dart';
export 'models_with_relations/one_to_one/address.dart';
export 'models_with_relations/one_to_one/citizen.dart';
export 'models_with_relations/one_to_one/company.dart';
export 'models_with_relations/one_to_one/town.dart';
export 'models_with_relations/self_relation/many_to_many/blocking.dart';
export 'models_with_relations/self_relation/many_to_many/member.dart';
export 'models_with_relations/self_relation/one_to_many/cat.dart';
export 'models_with_relations/self_relation/one_to_one/post.dart';
export 'module_datatype.dart';
export 'my_feature/models/my_feature_model.dart';
export 'my_trigger_type.dart';
export 'nullability.dart';
export 'nulls_distinct_data.dart';
export 'object_field_persist.dart';
export 'object_field_scopes.dart';
export 'object_with_bit.dart';
export 'object_with_bytedata.dart';
export 'object_with_custom_class.dart';
export 'object_with_duration.dart';
export 'object_with_dynamic.dart';
export 'object_with_enum.dart';
export 'object_with_enum_enhanced.dart';
export 'object_with_geography_geometry_collection.dart';
export 'object_with_geography_line_string.dart';
export 'object_with_geography_point.dart';
export 'object_with_geography_polygon.dart';
export 'object_with_half_vector.dart';
export 'object_with_index.dart';
export 'object_with_jsonb.dart';
export 'object_with_jsonb_class_level.dart';
export 'object_with_maps.dart';
export 'object_with_nullable_custom_class.dart';
export 'object_with_object.dart';
export 'object_with_parent.dart';
export 'object_with_sealed_class.dart';
export 'object_with_sealed_exception.dart';
export 'object_with_self_parent.dart';
export 'object_with_sparse_vector.dart';
export 'object_with_trgm.dart';
export 'object_with_uuid.dart';
export 'object_with_vector.dart';
export 'record.dart';
export 'related_unique_data.dart';
export 'required/exception_with_required_field.dart';
export 'required/model_with_required_field.dart';
export 'scopes/scope_none_fields.dart';
export 'scopes/scope_server_only_field_child.dart';
export 'scopes/scope_server_only_field.dart';
export 'scopes/serverOnly/default_server_only_class.dart';
export 'scopes/serverOnly/default_server_only_enum.dart';
export 'scopes/serverOnly/not_server_only_class.dart';
export 'scopes/serverOnly/not_server_only_enum.dart';
export 'scopes/server_only_class_field.dart';
export 'server_only_default.dart';
export 'session_auth_info.dart';
export 'shared_model_container.dart';
export 'shared_model_subclass.dart';
export 'simple_data.dart';
export 'simple_data_list.dart';
export 'simple_data_map.dart';
export 'simple_data_object.dart';
export 'simple_date_time.dart';
export 'subfolder/model_in_subfolder.dart';
export 'test_enum.dart';
export 'test_enum_default_serialization.dart';
export 'test_enum_enhanced.dart';
export 'test_enum_enhanced_by_name.dart';
export 'test_enum_stringified.dart';
export 'types.dart';
export 'types_list.dart';
export 'types_map.dart';
export 'types_record.dart';
export 'types_set.dart';
export 'types_set_required.dart';
export 'unique_data.dart';
export 'unique_data_with_non_persist.dart';
export 'upsert_test_model.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization
  get deserializationMetadata => _isc.ProtocolDeserialization.cached(
    this,
    types: const [
      _isc.getType<_ihs9bjzx.ByIndexEnumWithNameValue>,
      _isc.getType<_iwdug2n0.ByNameEnumWithNameValue>,
      _isc.getType<_ik6ri27s.CourseUuid>,
      _isc.getType<_icdgc05t.EnrollmentInt>,
      _isc.getType<_ibrjea6w.StudentUuid>,
      _isc.getType<_isj7c5mo.ArenaUuid>,
      _isc.getType<_ivdpnfmj.PlayerUuid>,
      _isc.getType<_ivehlt2f.TeamInt>,
      _isc.getType<_i3jtpxta.CommentInt>,
      _isc.getType<_iimgofmw.CustomerInt>,
      _isc.getType<_iywnby31.OrderUuid>,
      _isc.getType<_ifwqt4rb.AddressUuid>,
      _isc.getType<_idhvg1zk.CitizenInt>,
      _isc.getType<_i5vwm04a.CompanyUuid>,
      _isc.getType<_iu7osokh.TownInt>,
      _isc.getType<_ixc9sah8.ChangedIdTypeSelf>,
      _isc.getType<_i0xynk61.CustomIdRelated>,
      _isc.getType<_ifrvxa90.DateTimeIdDefaultModel>,
      _isc.getType<_ihp4odw2.DateTimeIdDefaultPersist>,
      _isc.getType<_iczrutgt.DateTimeIdModel>,
      _isc.getType<_ipaqbs0q.DurationIdModel>,
      _isc.getType<_irx335o3.IntIdModel>,
      _isc.getType<_izy2ul2j.StringIdModel>,
      _isc.getType<_i9zz7sfv.StringIdBase>,
      _isc.getType<_iqx2n66g.UuidIdModel>,
      _isc.getType<_icrmubzc.BigIntDefault>,
      _isc.getType<_i1xsun18.BigIntDefaultMix>,
      _isc.getType<_i332rqur.BigIntDefaultModel>,
      _isc.getType<_ia4nw21o.BigIntDefaultPersist>,
      _isc.getType<_ilirabmz.BoolDefault>,
      _isc.getType<_iwhzartq.BoolDefaultMix>,
      _isc.getType<_izvr7tnf.BoolDefaultModel>,
      _isc.getType<_i135uugo.BoolDefaultPersist>,
      _isc.getType<_iro0mlkq.DateTimeDefault>,
      _isc.getType<_igjm2894.DateTimeDefaultMix>,
      _isc.getType<_ivkcoq83.DateTimeDefaultModel>,
      _isc.getType<_iaqar0o9.DateTimeDefaultPersist>,
      _isc.getType<_izu05ym4.DoubleDefault>,
      _isc.getType<_iou6kksr.DoubleDefaultMix>,
      _isc.getType<_i9xv7g6i.DoubleDefaultModel>,
      _isc.getType<_iynhhcdw.DoubleDefaultPersist>,
      _isc.getType<_ixvw8l6s.DurationDefault>,
      _isc.getType<_ialx1ytx.DurationDefaultMix>,
      _isc.getType<_i5aouk9m.DurationDefaultModel>,
      _isc.getType<_ij5e1q2b.DurationDefaultPersist>,
      _isc.getType<_ihqxpva2.EnumDefault>,
      _isc.getType<_iyezrrxn.EnumDefaultMix>,
      _isc.getType<_iw4wb1ju.EnumDefaultModel>,
      _isc.getType<_i0p9yn0v.EnumDefaultPersist>,
      _isc.getType<_i4ekvn16.ByIndexEnum>,
      _isc.getType<_ihrgmscf.ByNameEnum>,
      _isc.getType<_iirkfcfb.DefaultValueEnum>,
      _isc.getType<_iv40kyzq.DefaultException>,
      _isc.getType<_i8t3u1nx.IntDefault>,
      _isc.getType<_iummzlp0.IntDefaultMix>,
      _isc.getType<_i4rypx08.IntDefaultModel>,
      _isc.getType<_imhmhhwa.IntDefaultPersist>,
      _isc.getType<_i4d8z6ds.StringDefault>,
      _isc.getType<_iu6k5fkj.StringDefaultMix>,
      _isc.getType<_ihmqo6od.StringDefaultModel>,
      _isc.getType<_ih6giyf6.StringDefaultPersist>,
      _isc.getType<_i2y701qf.UriDefault>,
      _isc.getType<_iib8h1yl.UriDefaultMix>,
      _isc.getType<_i1to0y5o.UriDefaultModel>,
      _isc.getType<_isi15w9f.UriDefaultPersist>,
      _isc.getType<_ihsadwhl.UuidDefault>,
      _isc.getType<_ignwr848.UuidDefaultMix>,
      _isc.getType<_i15gwzho.UuidDefaultModel>,
      _isc.getType<_i2v866bf.UuidDefaultPersist>,
      _isc.getType<_io8dlrxh.DeferrableRelationInitiallyDeferred>,
      _isc.getType<_inmfeda2.DeferrableRelationInitiallyImmediate>,
      _isc.getType<_izxfibiy.DeferrableRelationParent>,
      _isc.getType<_i9l9xrkt.EmptyModel>,
      _isc.getType<_ikufh0vd.EmptyModelRelationItem>,
      _isc.getType<_iw4y4x6s.EmptyModelWithTable>,
      _isc.getType<_iy7bezig.RelationEmptyModel>,
      _isc.getType<_i1vx2qjs.ExceptionDetail>,
      _isc.getType<_is77lrdb.ExceptionWithData>,
      _isc.getType<_ihvnwbvd.ExceptionWithModelList>,
      _isc.getType<_ikh95zxc.ChildClassExplicitColumn>,
      _isc.getType<_i1y2idkw.NonTableParentClass>,
      _isc.getType<_i7hqkfn7.ModifiedColumnName>,
      _isc.getType<_ix2lcsu0.Department>,
      _isc.getType<_ixlcmx78.Employee>,
      _isc.getType<_iw4adtsk.Contractor>,
      _isc.getType<_i83a3u3u.Service>,
      _isc.getType<_iox92era.TableWithExplicitColumnName>,
      _isc.getType<_isas41s9.ImmutableChildObject>,
      _isc.getType<_i8ali8rk.ImmutableChildObjectWithNoAdditionalFields>,
      _isc.getType<_ib4436rb.ImmutableObject>,
      _isc.getType<_i5o8gk0d.ImmutableObjectWithImmutableObject>,
      _isc.getType<_ifcovr71.ImmutableObjectWithList>,
      _isc.getType<_i7chvx7t.ImmutableObjectWithMap>,
      _isc.getType<_ijpel12b.ImmutableObjectWithMultipleFields>,
      _isc.getType<_im6ib46o.ImmutableObjectWithNoFields>,
      _isc.getType<_iz0jdatm.ImmutableObjectWithRecord>,
      _isc.getType<_ij73d01s.ImmutableObjectWithTable>,
      _isc.getType<_i6bj8wy3.ImmutableObjectWithTwentyFields>,
      _isc.getType<_ix35kamj.ChildClass>,
      _isc.getType<_ibdvdtnv.ChildWithDefault>,
      _isc.getType<_i57yjwwl.ChildClassWithoutId>,
      _isc.getType<_i4ydso50.ExtendedAppException>,
      _isc.getType<_iw7pve41.BaseAppException>,
      _isc.getType<_iaxkp5y4.NotFoundException>,
      _isc.getType<_iaxkp5y4.ValidationException>,
      _isc.getType<_io7upog0.ParentClass>,
      _isc.getType<_i5sz4l10.GrandparentClass>,
      _isc.getType<_ijexcijb.ParentClassWithoutId>,
      _isc.getType<_iolet7jc.GrandparentClassWithId>,
      _isc.getType<_i2aipqpt.ChildEntity>,
      _isc.getType<_i9odpwsh.BaseEntity>,
      _isc.getType<_ir6jlp3k.ParentEntity>,
      _isc.getType<_igefthms.NonServerOnlyParentClass>,
      _isc.getType<_iitvxe69.ParentWithDefault>,
      _isc.getType<_ipndfib1.PolymorphicGrandChild>,
      _isc.getType<_i11uofdz.PolymorphicChild>,
      _isc.getType<_iqb6eppn.PolymorphicChildContainer>,
      _isc.getType<_iw07om20.ModulePolymorphicChildContainer>,
      _isc.getType<_icfkf6u0.SimilarButNotParent>,
      _isc.getType<_i5oq3fsk.PolymorphicParent>,
      _isc.getType<_ih2dgm3r.UnrelatedToPolymorphism>,
      _isc.getType<_ij7m744x.SealedGrandChild>,
      _isc.getType<_ij7m744x.SealedChild>,
      _isc.getType<_iwv9x21d.SealedChildOnlyRequired>,
      _isc.getType<_iot07lpq.SealedListChild>,
      _isc.getType<_i620t4p6.SealedListItem>,
      _isc.getType<_ij7m744x.SealedOtherChild>,
      _isc.getType<_iycanyn2.CityWithLongTableName>,
      _isc.getType<_ifbzwpkm.OrganizationWithLongTableName>,
      _isc.getType<_iy2gklrg.PersonWithLongTableName>,
      _isc.getType<_i37b4f1x.MaxFieldName>,
      _isc.getType<_ilm8ux21.LongImplicitIdField>,
      _isc.getType<_i5zyye9l.LongImplicitIdFieldCollection>,
      _isc.getType<_irdava0x.RelationToMultipleMaxFieldName>,
      _isc.getType<_i14q426c.UserNote>,
      _isc.getType<_i0cmztzz.UserNoteCollection>,
      _isc.getType<_ivgcl1bh.UserNoteCollectionWithALongName>,
      _isc.getType<_i7zqea9a.UserNoteWithALongName>,
      _isc.getType<_ify1vf7h.MultipleMaxFieldName>,
      _isc.getType<_i0i33txy.City>,
      _isc.getType<_iffzpgud.Organization>,
      _isc.getType<_i9x7ls0c.Person>,
      _isc.getType<_iepu1h7u.BleedChild>,
      _isc.getType<_ipkncx5k.BleedRoot>,
      _isc.getType<_icno6wzp.FkRelationCompany>,
      _isc.getType<_is64bt6d.FkRelationEmployee>,
      _isc.getType<_iu6o6gsh.FkRelationOffice>,
      _isc.getType<_ilvqc6dx.GeneratedRelationCompany>,
      _isc.getType<_i3ralext.GeneratedRelationEmployee>,
      _isc.getType<_isfv2yco.GeneratedRelationOffice>,
      _isc.getType<_iy2buo88.Course>,
      _isc.getType<_i8v11x6h.Enrollment>,
      _isc.getType<_ig5mtn0e.Student>,
      _isc.getType<_ian3gu05.ObjectUser>,
      _isc.getType<_i1h6ufx7.ParentUser>,
      _isc.getType<_ikwieien.Arena>,
      _isc.getType<_ip8wmh4s.Player>,
      _isc.getType<_ifa5hwxy.Team>,
      _isc.getType<_ii7cxuye.Comment>,
      _isc.getType<_i1nwi4iv.Customer>,
      _isc.getType<_if51mnnb.Book>,
      _isc.getType<_itdsc4u0.Chapter>,
      _isc.getType<_is5jy3ez.Order>,
      _isc.getType<_i6uupgbr.Address>,
      _isc.getType<_igeuyxnu.Citizen>,
      _isc.getType<_if6srpch.Company>,
      _isc.getType<_igjnmbwc.Town>,
      _isc.getType<_ic5jbe8i.Blocking>,
      _isc.getType<_ijj92mp1.Member>,
      _isc.getType<_ib9keugy.Cat>,
      _isc.getType<_iyh1zt5l.Post>,
      _isc.getType<_ikm3lhvl.ModuleDatatype>,
      _isc.getType<_i6x889hl.MyFeatureModel>,
      _isc.getType<_i47v6vne.MyTriggerType>,
      _isc.getType<_il5sr7xc.Nullability>,
      _isc.getType<_iz2gvrid.NullsDistinctData>,
      _isc.getType<_i9ffbppf.ObjectFieldPersist>,
      _isc.getType<_iahgl0he.ObjectFieldScopes>,
      _isc.getType<_ioxr67zo.ObjectWithBit>,
      _isc.getType<_iz58zhle.ObjectWithByteData>,
      _isc.getType<_i6zp404a.ObjectWithCustomClass>,
      _isc.getType<_ijtijns8.ObjectWithDuration>,
      _isc.getType<_i9hzn3wb.ObjectWithDynamic>,
      _isc.getType<_ip2vqluy.ObjectWithEnum>,
      _isc.getType<_iwdrmoge.ObjectWithEnumEnhanced>,
      _isc.getType<_io7bb4tk.ObjectWithGeographyGeometryCollection>,
      _isc.getType<_icdfatkc.ObjectWithGeographyLineString>,
      _isc.getType<_i2wdw9b4.ObjectWithGeographyPoint>,
      _isc.getType<_ignhorhm.ObjectWithGeographyPolygon>,
      _isc.getType<_iy6ksgxz.ObjectWithHalfVector>,
      _isc.getType<_inemzov5.ObjectWithIndex>,
      _isc.getType<_ihyvenpw.ObjectWithJsonb>,
      _isc.getType<_i4p0t2g0.ObjectWithJsonbClassLevel>,
      _isc.getType<_i26q9u41.ObjectWithMaps>,
      _isc.getType<_i2qtgitl.ObjectWithNullableCustomClass>,
      _isc.getType<_i4hr2e9p.ObjectWithObject>,
      _isc.getType<_io0t3u2c.ObjectWithParent>,
      _isc.getType<_im4j7lpz.ObjectWithSealedClass>,
      _isc.getType<_itdevv9e.ObjectWithSealedException>,
      _isc.getType<_ihluvkmz.ObjectWithSelfParent>,
      _isc.getType<_i8t20dyr.ObjectWithSparseVector>,
      _isc.getType<_imx80w87.ObjectWithTrgm>,
      _isc.getType<_iusk9w05.ObjectWithUuid>,
      _isc.getType<_itmc4j9i.ObjectWithVector>,
      _isc.getType<_ificmsie.Record>,
      _isc.getType<_i2aw39a6.RelatedUniqueData>,
      _isc.getType<_iiggggl6.ExceptionWithRequiredField>,
      _isc.getType<_iv7egjxb.ModelWithRequiredField>,
      _isc.getType<_ixhyrkj6.ScopeNoneFields>,
      _isc.getType<_igfnl8bc.ScopeServerOnlyFieldChild>,
      _isc.getType<_it7f5mv0.ScopeServerOnlyField>,
      _isc.getType<_i8lxkh3j.DefaultServerOnlyClass>,
      _isc.getType<_i96dkulb.DefaultServerOnlyEnum>,
      _isc.getType<_ilb1g1z5.NotServerOnlyClass>,
      _isc.getType<_ik117x9c.NotServerOnlyEnum>,
      _isc.getType<_izzkyevr.ServerOnlyClassField>,
      _isc.getType<_iy81tiee.ServerOnlyDefault>,
      _isc.getType<_iz7kinop.SessionAuthInfo>,
      _isc.getType<_icmi6q0i.SharedModelContainer>,
      _isc.getType<_iu5vt3uc.SharedModelSubclass>,
      _isc.getType<_i0zisc0t.SimpleData>,
      _isc.getType<_iyexv7xa.SimpleDataList>,
      _isc.getType<_iu6b143l.SimpleDataMap>,
      _isc.getType<_ikkvbzqw.SimpleDataObject>,
      _isc.getType<_i1duz4kf.SimpleDateTime>,
      _isc.getType<_il2trryf.ModelInSubfolder>,
      _isc.getType<_ionapfu9.TestEnum>,
      _isc.getType<_icplrpi3.TestEnumDefaultSerialization>,
      _isc.getType<_it39smib.TestEnumEnhanced>,
      _isc.getType<_izw460bh.TestEnumEnhancedByName>,
      _isc.getType<_i7liykk2.TestEnumStringified>,
      _isc.getType<_iwxwszsz.Types>,
      _isc.getType<_irfb5ten.TypesList>,
      _isc.getType<_i81vljk7.TypesMap>,
      _isc.getType<_irmygd7t.TypesRecord>,
      _isc.getType<_iiutqksg.TypesSet>,
      _isc.getType<_ir494j8f.TypesSetRequired>,
      _isc.getType<_iufhyrjh.UniqueData>,
      _isc.getType<_ip8yzqii.UniqueDataWithNonPersist>,
      _isc.getType<_iwbeyn4p.UpsertTestModel>,
      _isc.getType<_ihs9bjzx.ByIndexEnumWithNameValue?>,
      _isc.getType<_iwdug2n0.ByNameEnumWithNameValue?>,
      _isc.getType<_ik6ri27s.CourseUuid?>,
      _isc.getType<_icdgc05t.EnrollmentInt?>,
      _isc.getType<_ibrjea6w.StudentUuid?>,
      _isc.getType<_isj7c5mo.ArenaUuid?>,
      _isc.getType<_ivdpnfmj.PlayerUuid?>,
      _isc.getType<_ivehlt2f.TeamInt?>,
      _isc.getType<_i3jtpxta.CommentInt?>,
      _isc.getType<_iimgofmw.CustomerInt?>,
      _isc.getType<_iywnby31.OrderUuid?>,
      _isc.getType<_ifwqt4rb.AddressUuid?>,
      _isc.getType<_idhvg1zk.CitizenInt?>,
      _isc.getType<_i5vwm04a.CompanyUuid?>,
      _isc.getType<_iu7osokh.TownInt?>,
      _isc.getType<_ixc9sah8.ChangedIdTypeSelf?>,
      _isc.getType<_i0xynk61.CustomIdRelated?>,
      _isc.getType<_ifrvxa90.DateTimeIdDefaultModel?>,
      _isc.getType<_ihp4odw2.DateTimeIdDefaultPersist?>,
      _isc.getType<_iczrutgt.DateTimeIdModel?>,
      _isc.getType<_ipaqbs0q.DurationIdModel?>,
      _isc.getType<_irx335o3.IntIdModel?>,
      _isc.getType<_izy2ul2j.StringIdModel?>,
      _isc.getType<_i9zz7sfv.StringIdBase?>,
      _isc.getType<_iqx2n66g.UuidIdModel?>,
      _isc.getType<_icrmubzc.BigIntDefault?>,
      _isc.getType<_i1xsun18.BigIntDefaultMix?>,
      _isc.getType<_i332rqur.BigIntDefaultModel?>,
      _isc.getType<_ia4nw21o.BigIntDefaultPersist?>,
      _isc.getType<_ilirabmz.BoolDefault?>,
      _isc.getType<_iwhzartq.BoolDefaultMix?>,
      _isc.getType<_izvr7tnf.BoolDefaultModel?>,
      _isc.getType<_i135uugo.BoolDefaultPersist?>,
      _isc.getType<_iro0mlkq.DateTimeDefault?>,
      _isc.getType<_igjm2894.DateTimeDefaultMix?>,
      _isc.getType<_ivkcoq83.DateTimeDefaultModel?>,
      _isc.getType<_iaqar0o9.DateTimeDefaultPersist?>,
      _isc.getType<_izu05ym4.DoubleDefault?>,
      _isc.getType<_iou6kksr.DoubleDefaultMix?>,
      _isc.getType<_i9xv7g6i.DoubleDefaultModel?>,
      _isc.getType<_iynhhcdw.DoubleDefaultPersist?>,
      _isc.getType<_ixvw8l6s.DurationDefault?>,
      _isc.getType<_ialx1ytx.DurationDefaultMix?>,
      _isc.getType<_i5aouk9m.DurationDefaultModel?>,
      _isc.getType<_ij5e1q2b.DurationDefaultPersist?>,
      _isc.getType<_ihqxpva2.EnumDefault?>,
      _isc.getType<_iyezrrxn.EnumDefaultMix?>,
      _isc.getType<_iw4wb1ju.EnumDefaultModel?>,
      _isc.getType<_i0p9yn0v.EnumDefaultPersist?>,
      _isc.getType<_i4ekvn16.ByIndexEnum?>,
      _isc.getType<_ihrgmscf.ByNameEnum?>,
      _isc.getType<_iirkfcfb.DefaultValueEnum?>,
      _isc.getType<_iv40kyzq.DefaultException?>,
      _isc.getType<_i8t3u1nx.IntDefault?>,
      _isc.getType<_iummzlp0.IntDefaultMix?>,
      _isc.getType<_i4rypx08.IntDefaultModel?>,
      _isc.getType<_imhmhhwa.IntDefaultPersist?>,
      _isc.getType<_i4d8z6ds.StringDefault?>,
      _isc.getType<_iu6k5fkj.StringDefaultMix?>,
      _isc.getType<_ihmqo6od.StringDefaultModel?>,
      _isc.getType<_ih6giyf6.StringDefaultPersist?>,
      _isc.getType<_i2y701qf.UriDefault?>,
      _isc.getType<_iib8h1yl.UriDefaultMix?>,
      _isc.getType<_i1to0y5o.UriDefaultModel?>,
      _isc.getType<_isi15w9f.UriDefaultPersist?>,
      _isc.getType<_ihsadwhl.UuidDefault?>,
      _isc.getType<_ignwr848.UuidDefaultMix?>,
      _isc.getType<_i15gwzho.UuidDefaultModel?>,
      _isc.getType<_i2v866bf.UuidDefaultPersist?>,
      _isc.getType<_io8dlrxh.DeferrableRelationInitiallyDeferred?>,
      _isc.getType<_inmfeda2.DeferrableRelationInitiallyImmediate?>,
      _isc.getType<_izxfibiy.DeferrableRelationParent?>,
      _isc.getType<_i9l9xrkt.EmptyModel?>,
      _isc.getType<_ikufh0vd.EmptyModelRelationItem?>,
      _isc.getType<_iw4y4x6s.EmptyModelWithTable?>,
      _isc.getType<_iy7bezig.RelationEmptyModel?>,
      _isc.getType<_i1vx2qjs.ExceptionDetail?>,
      _isc.getType<_is77lrdb.ExceptionWithData?>,
      _isc.getType<_ihvnwbvd.ExceptionWithModelList?>,
      _isc.getType<_ikh95zxc.ChildClassExplicitColumn?>,
      _isc.getType<_i1y2idkw.NonTableParentClass?>,
      _isc.getType<_i7hqkfn7.ModifiedColumnName?>,
      _isc.getType<_ix2lcsu0.Department?>,
      _isc.getType<_ixlcmx78.Employee?>,
      _isc.getType<_iw4adtsk.Contractor?>,
      _isc.getType<_i83a3u3u.Service?>,
      _isc.getType<_iox92era.TableWithExplicitColumnName?>,
      _isc.getType<_isas41s9.ImmutableChildObject?>,
      _isc.getType<_i8ali8rk.ImmutableChildObjectWithNoAdditionalFields?>,
      _isc.getType<_ib4436rb.ImmutableObject?>,
      _isc.getType<_i5o8gk0d.ImmutableObjectWithImmutableObject?>,
      _isc.getType<_ifcovr71.ImmutableObjectWithList?>,
      _isc.getType<_i7chvx7t.ImmutableObjectWithMap?>,
      _isc.getType<_ijpel12b.ImmutableObjectWithMultipleFields?>,
      _isc.getType<_im6ib46o.ImmutableObjectWithNoFields?>,
      _isc.getType<_iz0jdatm.ImmutableObjectWithRecord?>,
      _isc.getType<_ij73d01s.ImmutableObjectWithTable?>,
      _isc.getType<_i6bj8wy3.ImmutableObjectWithTwentyFields?>,
      _isc.getType<_ix35kamj.ChildClass?>,
      _isc.getType<_ibdvdtnv.ChildWithDefault?>,
      _isc.getType<_i57yjwwl.ChildClassWithoutId?>,
      _isc.getType<_i4ydso50.ExtendedAppException?>,
      _isc.getType<_iw7pve41.BaseAppException?>,
      _isc.getType<_iaxkp5y4.NotFoundException?>,
      _isc.getType<_iaxkp5y4.ValidationException?>,
      _isc.getType<_io7upog0.ParentClass?>,
      _isc.getType<_i5sz4l10.GrandparentClass?>,
      _isc.getType<_ijexcijb.ParentClassWithoutId?>,
      _isc.getType<_iolet7jc.GrandparentClassWithId?>,
      _isc.getType<_i2aipqpt.ChildEntity?>,
      _isc.getType<_i9odpwsh.BaseEntity?>,
      _isc.getType<_ir6jlp3k.ParentEntity?>,
      _isc.getType<_igefthms.NonServerOnlyParentClass?>,
      _isc.getType<_iitvxe69.ParentWithDefault?>,
      _isc.getType<_ipndfib1.PolymorphicGrandChild?>,
      _isc.getType<_i11uofdz.PolymorphicChild?>,
      _isc.getType<_iqb6eppn.PolymorphicChildContainer?>,
      _isc.getType<_iw07om20.ModulePolymorphicChildContainer?>,
      _isc.getType<_icfkf6u0.SimilarButNotParent?>,
      _isc.getType<_i5oq3fsk.PolymorphicParent?>,
      _isc.getType<_ih2dgm3r.UnrelatedToPolymorphism?>,
      _isc.getType<_ij7m744x.SealedGrandChild?>,
      _isc.getType<_ij7m744x.SealedChild?>,
      _isc.getType<_iwv9x21d.SealedChildOnlyRequired?>,
      _isc.getType<_iot07lpq.SealedListChild?>,
      _isc.getType<_i620t4p6.SealedListItem?>,
      _isc.getType<_ij7m744x.SealedOtherChild?>,
      _isc.getType<_iycanyn2.CityWithLongTableName?>,
      _isc.getType<_ifbzwpkm.OrganizationWithLongTableName?>,
      _isc.getType<_iy2gklrg.PersonWithLongTableName?>,
      _isc.getType<_i37b4f1x.MaxFieldName?>,
      _isc.getType<_ilm8ux21.LongImplicitIdField?>,
      _isc.getType<_i5zyye9l.LongImplicitIdFieldCollection?>,
      _isc.getType<_irdava0x.RelationToMultipleMaxFieldName?>,
      _isc.getType<_i14q426c.UserNote?>,
      _isc.getType<_i0cmztzz.UserNoteCollection?>,
      _isc.getType<_ivgcl1bh.UserNoteCollectionWithALongName?>,
      _isc.getType<_i7zqea9a.UserNoteWithALongName?>,
      _isc.getType<_ify1vf7h.MultipleMaxFieldName?>,
      _isc.getType<_i0i33txy.City?>,
      _isc.getType<_iffzpgud.Organization?>,
      _isc.getType<_i9x7ls0c.Person?>,
      _isc.getType<_iepu1h7u.BleedChild?>,
      _isc.getType<_ipkncx5k.BleedRoot?>,
      _isc.getType<_icno6wzp.FkRelationCompany?>,
      _isc.getType<_is64bt6d.FkRelationEmployee?>,
      _isc.getType<_iu6o6gsh.FkRelationOffice?>,
      _isc.getType<_ilvqc6dx.GeneratedRelationCompany?>,
      _isc.getType<_i3ralext.GeneratedRelationEmployee?>,
      _isc.getType<_isfv2yco.GeneratedRelationOffice?>,
      _isc.getType<_iy2buo88.Course?>,
      _isc.getType<_i8v11x6h.Enrollment?>,
      _isc.getType<_ig5mtn0e.Student?>,
      _isc.getType<_ian3gu05.ObjectUser?>,
      _isc.getType<_i1h6ufx7.ParentUser?>,
      _isc.getType<_ikwieien.Arena?>,
      _isc.getType<_ip8wmh4s.Player?>,
      _isc.getType<_ifa5hwxy.Team?>,
      _isc.getType<_ii7cxuye.Comment?>,
      _isc.getType<_i1nwi4iv.Customer?>,
      _isc.getType<_if51mnnb.Book?>,
      _isc.getType<_itdsc4u0.Chapter?>,
      _isc.getType<_is5jy3ez.Order?>,
      _isc.getType<_i6uupgbr.Address?>,
      _isc.getType<_igeuyxnu.Citizen?>,
      _isc.getType<_if6srpch.Company?>,
      _isc.getType<_igjnmbwc.Town?>,
      _isc.getType<_ic5jbe8i.Blocking?>,
      _isc.getType<_ijj92mp1.Member?>,
      _isc.getType<_ib9keugy.Cat?>,
      _isc.getType<_iyh1zt5l.Post?>,
      _isc.getType<_ikm3lhvl.ModuleDatatype?>,
      _isc.getType<_i6x889hl.MyFeatureModel?>,
      _isc.getType<_i47v6vne.MyTriggerType?>,
      _isc.getType<_il5sr7xc.Nullability?>,
      _isc.getType<_iz2gvrid.NullsDistinctData?>,
      _isc.getType<_i9ffbppf.ObjectFieldPersist?>,
      _isc.getType<_iahgl0he.ObjectFieldScopes?>,
      _isc.getType<_ioxr67zo.ObjectWithBit?>,
      _isc.getType<_iz58zhle.ObjectWithByteData?>,
      _isc.getType<_i6zp404a.ObjectWithCustomClass?>,
      _isc.getType<_ijtijns8.ObjectWithDuration?>,
      _isc.getType<_i9hzn3wb.ObjectWithDynamic?>,
      _isc.getType<_ip2vqluy.ObjectWithEnum?>,
      _isc.getType<_iwdrmoge.ObjectWithEnumEnhanced?>,
      _isc.getType<_io7bb4tk.ObjectWithGeographyGeometryCollection?>,
      _isc.getType<_icdfatkc.ObjectWithGeographyLineString?>,
      _isc.getType<_i2wdw9b4.ObjectWithGeographyPoint?>,
      _isc.getType<_ignhorhm.ObjectWithGeographyPolygon?>,
      _isc.getType<_iy6ksgxz.ObjectWithHalfVector?>,
      _isc.getType<_inemzov5.ObjectWithIndex?>,
      _isc.getType<_ihyvenpw.ObjectWithJsonb?>,
      _isc.getType<_i4p0t2g0.ObjectWithJsonbClassLevel?>,
      _isc.getType<_i26q9u41.ObjectWithMaps?>,
      _isc.getType<_i2qtgitl.ObjectWithNullableCustomClass?>,
      _isc.getType<_i4hr2e9p.ObjectWithObject?>,
      _isc.getType<_io0t3u2c.ObjectWithParent?>,
      _isc.getType<_im4j7lpz.ObjectWithSealedClass?>,
      _isc.getType<_itdevv9e.ObjectWithSealedException?>,
      _isc.getType<_ihluvkmz.ObjectWithSelfParent?>,
      _isc.getType<_i8t20dyr.ObjectWithSparseVector?>,
      _isc.getType<_imx80w87.ObjectWithTrgm?>,
      _isc.getType<_iusk9w05.ObjectWithUuid?>,
      _isc.getType<_itmc4j9i.ObjectWithVector?>,
      _isc.getType<_ificmsie.Record?>,
      _isc.getType<_i2aw39a6.RelatedUniqueData?>,
      _isc.getType<_iiggggl6.ExceptionWithRequiredField?>,
      _isc.getType<_iv7egjxb.ModelWithRequiredField?>,
      _isc.getType<_ixhyrkj6.ScopeNoneFields?>,
      _isc.getType<_igfnl8bc.ScopeServerOnlyFieldChild?>,
      _isc.getType<_it7f5mv0.ScopeServerOnlyField?>,
      _isc.getType<_i8lxkh3j.DefaultServerOnlyClass?>,
      _isc.getType<_i96dkulb.DefaultServerOnlyEnum?>,
      _isc.getType<_ilb1g1z5.NotServerOnlyClass?>,
      _isc.getType<_ik117x9c.NotServerOnlyEnum?>,
      _isc.getType<_izzkyevr.ServerOnlyClassField?>,
      _isc.getType<_iy81tiee.ServerOnlyDefault?>,
      _isc.getType<_iz7kinop.SessionAuthInfo?>,
      _isc.getType<_icmi6q0i.SharedModelContainer?>,
      _isc.getType<_iu5vt3uc.SharedModelSubclass?>,
      _isc.getType<_i0zisc0t.SimpleData?>,
      _isc.getType<_iyexv7xa.SimpleDataList?>,
      _isc.getType<_iu6b143l.SimpleDataMap?>,
      _isc.getType<_ikkvbzqw.SimpleDataObject?>,
      _isc.getType<_i1duz4kf.SimpleDateTime?>,
      _isc.getType<_il2trryf.ModelInSubfolder?>,
      _isc.getType<_ionapfu9.TestEnum?>,
      _isc.getType<_icplrpi3.TestEnumDefaultSerialization?>,
      _isc.getType<_it39smib.TestEnumEnhanced?>,
      _isc.getType<_izw460bh.TestEnumEnhancedByName?>,
      _isc.getType<_i7liykk2.TestEnumStringified?>,
      _isc.getType<_iwxwszsz.Types?>,
      _isc.getType<_irfb5ten.TypesList?>,
      _isc.getType<_i81vljk7.TypesMap?>,
      _isc.getType<_irmygd7t.TypesRecord?>,
      _isc.getType<_iiutqksg.TypesSet?>,
      _isc.getType<_ir494j8f.TypesSetRequired?>,
      _isc.getType<_iufhyrjh.UniqueData?>,
      _isc.getType<_ip8yzqii.UniqueDataWithNonPersist?>,
      _isc.getType<_iwbeyn4p.UpsertTestModel?>,
      _isc.getType<List<_icdgc05t.EnrollmentInt>>,
      _isc.getType<List<_icdgc05t.EnrollmentInt>?>,
      _isc.getType<List<_ivdpnfmj.PlayerUuid>>,
      _isc.getType<List<_ivdpnfmj.PlayerUuid>?>,
      _isc.getType<List<_iywnby31.OrderUuid>>,
      _isc.getType<List<_iywnby31.OrderUuid>?>,
      _isc.getType<List<_i3jtpxta.CommentInt>>,
      _isc.getType<List<_i3jtpxta.CommentInt>?>,
      _isc.getType<List<_ixc9sah8.ChangedIdTypeSelf>>,
      _isc.getType<List<_ixc9sah8.ChangedIdTypeSelf>?>,
      _isc.getType<List<_i0xynk61.CustomIdRelated>>,
      _isc.getType<List<_i0xynk61.CustomIdRelated>?>,
      _isc.getType<List<_ikufh0vd.EmptyModelRelationItem>>,
      _isc.getType<List<_ikufh0vd.EmptyModelRelationItem>?>,
      _isc.getType<List<String>>,
      _isc.getType<List<_i1vx2qjs.ExceptionDetail>>,
      _isc.getType<List<_ixlcmx78.Employee>>,
      _isc.getType<List<_ixlcmx78.Employee>?>,
      _isc.getType<Map<String, String>>,
      _isc.getType<(int, String)>,
      _isc.getType<List<_i2aipqpt.ChildEntity>>,
      _isc.getType<List<_i2aipqpt.ChildEntity>?>,
      _isc.getType<List<_i11uofdz.PolymorphicChild>>,
      _isc.getType<List<_i11uofdz.PolymorphicChild?>>,
      _isc.getType<Map<String, _i11uofdz.PolymorphicChild>>,
      _isc.getType<Map<String, _i11uofdz.PolymorphicChild?>>,
      _isc.getType<List<_i89s5423.ModulePolymorphicChild>>,
      _isc.getType<Map<String, _i89s5423.ModulePolymorphicChild>>,
      _isc.getType<List<_i620t4p6.SealedListItem>>,
      _isc.getType<List<_iy2gklrg.PersonWithLongTableName>>,
      _isc.getType<List<_iy2gklrg.PersonWithLongTableName>?>,
      _isc.getType<List<_ifbzwpkm.OrganizationWithLongTableName>>,
      _isc.getType<List<_ifbzwpkm.OrganizationWithLongTableName>?>,
      _isc.getType<List<_ilm8ux21.LongImplicitIdField>>,
      _isc.getType<List<_ilm8ux21.LongImplicitIdField>?>,
      _isc.getType<List<_ify1vf7h.MultipleMaxFieldName>>,
      _isc.getType<List<_ify1vf7h.MultipleMaxFieldName>?>,
      _isc.getType<List<_i14q426c.UserNote>>,
      _isc.getType<List<_i14q426c.UserNote>?>,
      _isc.getType<List<_i7zqea9a.UserNoteWithALongName>>,
      _isc.getType<List<_i7zqea9a.UserNoteWithALongName>?>,
      _isc.getType<List<_i9x7ls0c.Person>>,
      _isc.getType<List<_i9x7ls0c.Person>?>,
      _isc.getType<List<_iffzpgud.Organization>>,
      _isc.getType<List<_iffzpgud.Organization>?>,
      _isc.getType<List<_is64bt6d.FkRelationEmployee>>,
      _isc.getType<List<_is64bt6d.FkRelationEmployee>?>,
      _isc.getType<List<_i3ralext.GeneratedRelationEmployee>>,
      _isc.getType<List<_i3ralext.GeneratedRelationEmployee>?>,
      _isc.getType<List<_i8v11x6h.Enrollment>>,
      _isc.getType<List<_i8v11x6h.Enrollment>?>,
      _isc.getType<List<_ip8wmh4s.Player>>,
      _isc.getType<List<_ip8wmh4s.Player>?>,
      _isc.getType<List<_is5jy3ez.Order>>,
      _isc.getType<List<_is5jy3ez.Order>?>,
      _isc.getType<List<_itdsc4u0.Chapter>>,
      _isc.getType<List<_itdsc4u0.Chapter>?>,
      _isc.getType<List<_ii7cxuye.Comment>>,
      _isc.getType<List<_ii7cxuye.Comment>?>,
      _isc.getType<List<_ic5jbe8i.Blocking>>,
      _isc.getType<List<_ic5jbe8i.Blocking>?>,
      _isc.getType<List<_ib9keugy.Cat>>,
      _isc.getType<List<_ib9keugy.Cat>?>,
      _isc.getType<List<_i89s5423.ModuleClass>>,
      _isc.getType<Map<String, _i89s5423.ModuleClass>>,
      _isc.getType<(_i89s5423.ModuleClass,)?>,
      _isc.getType<List<int>>,
      _isc.getType<List<int>?>,
      _isc.getType<List<int?>>,
      _isc.getType<List<int?>?>,
      _isc.getType<List<_i0zisc0t.SimpleData>>,
      _isc.getType<List<_i0zisc0t.SimpleData>?>,
      _isc.getType<List<_i0zisc0t.SimpleData?>>,
      _isc.getType<List<_i0zisc0t.SimpleData?>?>,
      _isc.getType<List<DateTime>>,
      _isc.getType<List<DateTime>?>,
      _isc.getType<List<DateTime?>>,
      _isc.getType<List<DateTime?>?>,
      _isc.getType<List<_idt.ByteData>>,
      _isc.getType<List<_idt.ByteData>?>,
      _isc.getType<List<_idt.ByteData?>>,
      _isc.getType<List<_idt.ByteData?>?>,
      _isc.getType<List<Duration>>,
      _isc.getType<List<Duration>?>,
      _isc.getType<List<Duration?>>,
      _isc.getType<List<Duration?>?>,
      _isc.getType<List<_isc.UuidValue>>,
      _isc.getType<List<_isc.UuidValue>?>,
      _isc.getType<List<_isc.UuidValue?>>,
      _isc.getType<List<_isc.UuidValue?>?>,
      _isc.getType<Map<String, int>>,
      _isc.getType<Map<String, int>?>,
      _isc.getType<Map<String, int?>>,
      _isc.getType<Map<String, int?>?>,
      _isc.getType<_ilwf0zl1.CustomClassWithoutProtocolSerialization>,
      _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerialization>,
      _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerializationMethod>,
      _isc.getType<dynamic>,
      _isc.getType<List<dynamic>>,
      _isc.getType<Map<String, dynamic>>,
      _isc.getType<Set<dynamic>>,
      _isc.getType<Map<dynamic, dynamic>>,
      _isc.getType<List<_ionapfu9.TestEnum>>,
      _isc.getType<List<_ionapfu9.TestEnum?>>,
      _isc.getType<List<List<_ionapfu9.TestEnum>>>,
      _isc.getType<List<_it39smib.TestEnumEnhanced>>,
      _isc.getType<List<_izw460bh.TestEnumEnhancedByName>>,
      _isc.getType<List<String>?>,
      _isc.getType<Map<String, _i0zisc0t.SimpleData>>,
      _isc.getType<Map<String, DateTime>>,
      _isc.getType<Map<String, _idt.ByteData>>,
      _isc.getType<Map<String, Duration>>,
      _isc.getType<Map<String, _isc.UuidValue>>,
      _isc.getType<Map<String, _i0zisc0t.SimpleData?>>,
      _isc.getType<Map<String, String?>>,
      _isc.getType<Map<String, DateTime?>>,
      _isc.getType<Map<String, _idt.ByteData?>>,
      _isc.getType<Map<String, Duration?>>,
      _isc.getType<Map<String, _isc.UuidValue?>>,
      _isc.getType<Map<int, int>>,
      _isc.getType<_ilwf0zl1.CustomClassWithoutProtocolSerialization?>,
      _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerialization?>,
      _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerializationMethod?>,
      _isc.getType<List<List<_i0zisc0t.SimpleData>>>,
      _isc.getType<List<List<_i0zisc0t.SimpleData>>?>,
      _isc.getType<Map<String, List<List<Map<int, _i0zisc0t.SimpleData>>?>>>,
      _isc.getType<List<List<Map<int, _i0zisc0t.SimpleData>>?>>,
      _isc.getType<List<Map<int, _i0zisc0t.SimpleData>>>,
      _isc.getType<Map<int, _i0zisc0t.SimpleData>>,
      _isc.getType<List<Map<int, _i0zisc0t.SimpleData>>?>,
      _isc.getType<Map<String, List<List<Map<int, _i0zisc0t.SimpleData>>?>>?>,
      _isc.getType<List<Map<int, _i0zisc0t.SimpleData>>?>,
      _isc.getType<Map<String, Map<int, _i0zisc0t.SimpleData>>>,
      _isc.getType<Map<String, Map<int, _i0zisc0t.SimpleData>>?>,
      _isc.getType<List<_ij7m744x.SealedParent>>,
      _isc.getType<List<_iaxkp5y4.SealedAppException>>,
      _isc.getType<(bool,)?>,
      _isc.getType<List<_ilwf0zl1.SharedModel>>,
      _isc.getType<List<_ilwf0zl1.SharedModel?>>,
      _isc.getType<List<_ilwf0zl1.SharedModel>?>,
      _isc.getType<Map<String, _ilwf0zl1.SharedModel>>,
      _isc.getType<Map<String, _ilwf0zl1.SharedModel>?>,
      _isc.getType<Map<String, _ilwf0zl1.SharedSubclass>>,
      _isc.getType<Set<_ilwf0zl1.SharedModel>>,
      _isc.getType<Set<_ilwf0zl1.SharedModel>?>,
      _isc.getType<List<_i7liykk2.TestEnumStringified>>,
      _isc.getType<List<_i7liykk2.TestEnumStringified>?>,
      _isc.getType<(_i7liykk2.TestEnumStringified,)?>,
      _isc.getType<List<(_i7liykk2.TestEnumStringified,)>>,
      _isc.getType<(_i7liykk2.TestEnumStringified,)>,
      _isc.getType<List<(_i7liykk2.TestEnumStringified,)>?>,
      _isc.getType<(_i7liykk2.TestEnumStringified,)>,
      _isc.getType<(_il5sr7xc.Nullability,)?>,
      _isc.getType<({_i7liykk2.TestEnumStringified value})?>,
      _isc.getType<List<({_i7liykk2.TestEnumStringified value})>>,
      _isc.getType<({_i7liykk2.TestEnumStringified value})>,
      _isc.getType<List<({_i7liykk2.TestEnumStringified value})>?>,
      _isc.getType<({_i7liykk2.TestEnumStringified value})>,
      _isc.getType<({_i89s5423.ModuleClass value})?>,
      _isc.getType<({_il5sr7xc.Nullability value})?>,
      _isc.getType<Map<int, int>?>,
      _isc.getType<Set<int>>,
      _isc.getType<Set<int>?>,
      _isc.getType<(String, {Uri? optionalUri})?>,
      _isc.getType<List<bool>>,
      _isc.getType<List<bool>?>,
      _isc.getType<List<double>>,
      _isc.getType<List<double>?>,
      _isc.getType<List<Uri>>,
      _isc.getType<List<Uri>?>,
      _isc.getType<List<BigInt>>,
      _isc.getType<List<BigInt>?>,
      _isc.getType<List<_ionapfu9.TestEnum>?>,
      _isc.getType<List<_iwxwszsz.Types>>,
      _isc.getType<List<_iwxwszsz.Types>?>,
      _isc.getType<List<Map<String, _iwxwszsz.Types>>>,
      _isc.getType<Map<String, _iwxwszsz.Types>>,
      _isc.getType<List<Map<String, _iwxwszsz.Types>>?>,
      _isc.getType<List<List<_iwxwszsz.Types>>>,
      _isc.getType<List<List<_iwxwszsz.Types>>?>,
      _isc.getType<List<(int,)>>,
      _isc.getType<(int,)>,
      _isc.getType<List<(int,)>?>,
      _isc.getType<(int,)>,
      _isc.getType<List<(int,)?>>,
      _isc.getType<(int,)?>,
      _isc.getType<List<(int,)?>?>,
      _isc.getType<(int,)?>,
      _isc.getType<List<(_ionapfu9.TestEnum,)>>,
      _isc.getType<(_ionapfu9.TestEnum,)>,
      _isc.getType<List<(_ionapfu9.TestEnum,)>?>,
      _isc.getType<(_ionapfu9.TestEnum,)>,
      _isc.getType<Map<int, String>>,
      _isc.getType<Map<int, String>?>,
      _isc.getType<Map<bool, String>>,
      _isc.getType<Map<bool, String>?>,
      _isc.getType<Map<double, String>>,
      _isc.getType<Map<double, String>?>,
      _isc.getType<Map<DateTime, String>>,
      _isc.getType<Map<DateTime, String>?>,
      _isc.getType<Map<String, String>?>,
      _isc.getType<Map<_idt.ByteData, String>>,
      _isc.getType<Map<_idt.ByteData, String>?>,
      _isc.getType<Map<Duration, String>>,
      _isc.getType<Map<Duration, String>?>,
      _isc.getType<Map<_isc.UuidValue, String>>,
      _isc.getType<Map<_isc.UuidValue, String>?>,
      _isc.getType<Map<Uri, String>>,
      _isc.getType<Map<Uri, String>?>,
      _isc.getType<Map<BigInt, String>>,
      _isc.getType<Map<BigInt, String>?>,
      _isc.getType<Map<_ionapfu9.TestEnum, String>>,
      _isc.getType<Map<_ionapfu9.TestEnum, String>?>,
      _isc.getType<Map<_i7liykk2.TestEnumStringified, String>>,
      _isc.getType<Map<_i7liykk2.TestEnumStringified, String>?>,
      _isc.getType<Map<_iwxwszsz.Types, String>>,
      _isc.getType<Map<_iwxwszsz.Types, String>?>,
      _isc.getType<Map<Map<_iwxwszsz.Types, String>, String>>,
      _isc.getType<Map<Map<_iwxwszsz.Types, String>, String>?>,
      _isc.getType<Map<List<_iwxwszsz.Types>, String>>,
      _isc.getType<Map<List<_iwxwszsz.Types>, String>?>,
      _isc.getType<Map<(String,), String>>,
      _isc.getType<(String,)>,
      _isc.getType<Map<(String,), String>?>,
      _isc.getType<(String,)>,
      _isc.getType<Map<String, bool>>,
      _isc.getType<Map<String, bool>?>,
      _isc.getType<Map<String, double>>,
      _isc.getType<Map<String, double>?>,
      _isc.getType<Map<String, DateTime>?>,
      _isc.getType<Map<String, _idt.ByteData>?>,
      _isc.getType<Map<String, Duration>?>,
      _isc.getType<Map<String, _isc.UuidValue>?>,
      _isc.getType<Map<String, Uri>>,
      _isc.getType<Map<String, Uri>?>,
      _isc.getType<Map<String, BigInt>>,
      _isc.getType<Map<String, BigInt>?>,
      _isc.getType<Map<String, _ionapfu9.TestEnum>>,
      _isc.getType<Map<String, _ionapfu9.TestEnum>?>,
      _isc.getType<Map<String, _i7liykk2.TestEnumStringified>>,
      _isc.getType<Map<String, _i7liykk2.TestEnumStringified>?>,
      _isc.getType<Map<String, _iwxwszsz.Types>?>,
      _isc.getType<Map<String, Map<String, _iwxwszsz.Types>>>,
      _isc.getType<Map<String, Map<String, _iwxwszsz.Types>>?>,
      _isc.getType<Map<String, List<_iwxwszsz.Types>>>,
      _isc.getType<Map<String, List<_iwxwszsz.Types>>?>,
      _isc.getType<Map<String, (String,)>>,
      _isc.getType<(String,)>,
      _isc.getType<Map<String, (String,)>?>,
      _isc.getType<(String,)>,
      _isc.getType<Map<String, (String,)?>>,
      _isc.getType<(String,)?>,
      _isc.getType<Map<String, (String,)?>?>,
      _isc.getType<(String,)?>,
      _isc.getType<Map<(String,)?, String>>,
      _isc.getType<(String,)?>,
      _isc.getType<Map<(String,)?, String>?>,
      _isc.getType<(String,)?>,
      _isc.getType<(int,)?>,
      _isc.getType<(double,)?>,
      _isc.getType<(DateTime,)?>,
      _isc.getType<(String,)?>,
      _isc.getType<(_idt.ByteData,)?>,
      _isc.getType<(Duration,)?>,
      _isc.getType<(_isc.UuidValue,)?>,
      _isc.getType<(Uri,)?>,
      _isc.getType<(BigInt,)?>,
      _isc.getType<(_ionapfu9.TestEnum,)?>,
      _isc.getType<(List<int>,)?>,
      _isc.getType<(Map<int, int>,)?>,
      _isc.getType<(Set<int>,)?>,
      _isc.getType<(_i0zisc0t.SimpleData,)?>,
      _isc.getType<({_i0zisc0t.SimpleData namedModel})?>,
      _isc.getType<(_i0zisc0t.SimpleData, {_i0zisc0t.SimpleData namedModel})?>,
      _isc.getType<((int, String), {(int, String) namedNestedRecord})?>,
      _isc.getType<
        (
          (List<(_i0zisc0t.SimpleData,)>,), {
          (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
          namedNestedRecord,
        })?
      >,
      _isc.getType<Set<bool>>,
      _isc.getType<Set<bool>?>,
      _isc.getType<Set<double>>,
      _isc.getType<Set<double>?>,
      _isc.getType<Set<DateTime>>,
      _isc.getType<Set<DateTime>?>,
      _isc.getType<Set<String>>,
      _isc.getType<Set<String>?>,
      _isc.getType<Set<_idt.ByteData>>,
      _isc.getType<Set<_idt.ByteData>?>,
      _isc.getType<Set<Duration>>,
      _isc.getType<Set<Duration>?>,
      _isc.getType<Set<_isc.UuidValue>>,
      _isc.getType<Set<_isc.UuidValue>?>,
      _isc.getType<Set<BigInt>>,
      _isc.getType<Set<BigInt>?>,
      _isc.getType<Set<_ionapfu9.TestEnum>>,
      _isc.getType<Set<_ionapfu9.TestEnum>?>,
      _isc.getType<Set<_i7liykk2.TestEnumStringified>>,
      _isc.getType<Set<_i7liykk2.TestEnumStringified>?>,
      _isc.getType<Set<_iwxwszsz.Types>>,
      _isc.getType<Set<_iwxwszsz.Types>?>,
      _isc.getType<Set<Map<String, _iwxwszsz.Types>>>,
      _isc.getType<Set<Map<String, _iwxwszsz.Types>>?>,
      _isc.getType<Set<List<_iwxwszsz.Types>>>,
      _isc.getType<Set<List<_iwxwszsz.Types>>?>,
      _isc.getType<Set<(int,)>>,
      _isc.getType<(int,)>,
      _isc.getType<Set<(int,)>?>,
      _isc.getType<(int,)>,
      _isc.getType<Set<(int,)?>>,
      _isc.getType<(int,)?>,
      _isc.getType<Set<(int,)?>?>,
      _isc.getType<(int,)?>,
      _isc.getType<List<String>>,
      _isc.getType<List<String>?>,
      _isc.getType<List<_i68e2f8e.SimpleData>>,
      _isc.getType<List<int>>,
      _isc.getType<List<List<int>>>,
      _isc.getType<List<int>?>,
      _isc.getType<List<List<int>?>>,
      _isc.getType<List<int>?>,
      _isc.getType<List<List<int>>?>,
      _isc.getType<List<int?>>,
      _isc.getType<List<int?>?>,
      _isc.getType<List<double>>,
      _isc.getType<List<double?>>,
      _isc.getType<List<bool>>,
      _isc.getType<List<bool?>>,
      _isc.getType<List<String?>>,
      _isc.getType<List<DateTime>>,
      _isc.getType<List<DateTime?>>,
      _isc.getType<List<_idt.ByteData>>,
      _isc.getType<List<_idt.ByteData?>>,
      _isc.getType<List<_i68e2f8e.SimpleData?>>,
      _isc.getType<List<_i68e2f8e.SimpleData>?>,
      _isc.getType<List<_i68e2f8e.SimpleData?>?>,
      _isc.getType<List<Duration>>,
      _isc.getType<List<Duration?>>,
      _isc.getType<Map<String, int>>,
      _isc.getType<Map<String, int>?>,
      _isc.getType<Map<String, Map<String, int>>>,
      _isc.getType<Map<String, int?>>,
      _isc.getType<Map<String, int?>?>,
      _isc.getType<Map<int, int>>,
      _isc.getType<Map<String, Map<int, int>>>,
      _isc.getType<Map<_ih5exyov.TestEnum, int>>,
      _isc.getType<Map<String, _ih5exyov.TestEnum>>,
      _isc.getType<Map<String, double>>,
      _isc.getType<Map<String, double?>>,
      _isc.getType<Map<String, bool>>,
      _isc.getType<Map<String, bool?>>,
      _isc.getType<Map<String, String>>,
      _isc.getType<Map<String, String?>>,
      _isc.getType<Map<String, DateTime>>,
      _isc.getType<Map<String, DateTime?>>,
      _isc.getType<Map<String, _idt.ByteData>>,
      _isc.getType<Map<String, _idt.ByteData?>>,
      _isc.getType<Map<String, _i68e2f8e.SimpleData>>,
      _isc.getType<Map<int, _i68e2f8e.SimpleData>>,
      _isc.getType<Map<int, _i68e2f8e.SimpleData?>>,
      _isc.getType<Map<int, _i68e2f8e.SimpleData?>?>,
      _isc.getType<Map<String, _i68e2f8e.SimpleData?>>,
      _isc.getType<Map<String, _i68e2f8e.SimpleData>?>,
      _isc.getType<Map<String, _i68e2f8e.SimpleData?>?>,
      _isc.getType<Map<String, Duration>>,
      _isc.getType<Map<String, Duration?>>,
      _isc.getType<Map<(Map<int, String>, String), String>>,
      _isc.getType<(Map<int, String>, String)>,
      _isc.getType<(Map<int, String>, String)>,
      _isc.getType<Map<int, String>>,
      _isc.getType<Map<String, (Map<int, int>,)>>,
      _isc.getType<(Map<int, int>,)>,
      _isc.getType<(Map<int, int>,)>,
      _isc.getType<Map<DateTime, bool>>,
      _isc.getType<Map<DateTime, bool>?>,
      _isc.getType<Map<int, String>?>,
      _isc.getType<List<_i312scxx.UserInfo>>,
      _isc.getType<Set<int>>,
      _isc.getType<Set<_i68e2f8e.SimpleData>>,
      _isc.getType<List<Set<_i68e2f8e.SimpleData>>>,
      _isc.getType<(int, BigInt)>,
      _isc.getType<(String, _itefpq8v.PolymorphicParent)>,
      _isc.getType<(int,)>,
      _isc.getType<(int,)?>,
      _isc.getType<(int?,)>,
      _isc.getType<(int?,)?>,
      _isc.getType<(int, String)>,
      _isc.getType<(int, String)?>,
      _isc.getType<(int, _i68e2f8e.SimpleData)>,
      _isc.getType<(int, _i68e2f8e.SimpleData)?>,
      _isc.getType<(List<_i68e2f8e.SimpleData>, int)>,
      _isc.getType<(Map<String, int>,)>,
      _isc.getType<(Set<(int,)>,)>,
      _isc.getType<Set<(int,)>>,
      _isc.getType<(int,)>,
      _isc.getType<({int number, String text})>,
      _isc.getType<({int number, String text})?>,
      _isc.getType<({_i68e2f8e.SimpleData data, int number})>,
      _isc.getType<({_i68e2f8e.SimpleData data, int number})?>,
      _isc.getType<({_i68e2f8e.SimpleData? data, int? number})>,
      _isc.getType<({int count, List<_i68e2f8e.SimpleData>? rows})?>,
      _isc.getType<({Map<int, int> intIntMap})>,
      _isc.getType<({Set<(bool,)> boolSet})>,
      _isc.getType<Set<(bool,)>>,
      _isc.getType<(bool,)>,
      _isc.getType<(bool,)>,
      _isc.getType<(Map<(Map<int, String>, String), String>,)>,
      _isc.getType<(int, {_i68e2f8e.SimpleData data})>,
      _isc.getType<(int, {_i68e2f8e.SimpleData data})?>,
      _isc.getType<List<(int, _i68e2f8e.SimpleData)>>,
      _isc.getType<(int, _i68e2f8e.SimpleData)>,
      _isc.getType<List<(int, _i68e2f8e.SimpleData)?>>,
      _isc.getType<(int, _i68e2f8e.SimpleData)?>,
      _isc.getType<List<(List<_i68e2f8e.SimpleData>, int)?>>,
      _isc.getType<(List<_i68e2f8e.SimpleData>, int)?>,
      _isc.getType<List<(List<_i68e2f8e.SimpleData>, int)?>?>,
      _isc.getType<(List<_i68e2f8e.SimpleData>, int)?>,
      _isc.getType<(List<_i68e2f8e.SimpleData>, int)?>,
      _isc.getType<Set<(int, _i68e2f8e.SimpleData)>>,
      _isc.getType<(int, _i68e2f8e.SimpleData)>,
      _isc.getType<Set<(int, _i68e2f8e.SimpleData)?>>,
      _isc.getType<(int, _i68e2f8e.SimpleData)?>,
      _isc.getType<(int, _i68e2f8e.SimpleData)>,
      _isc.getType<Set<(int, _i68e2f8e.SimpleData)>?>,
      _isc.getType<(int, _i68e2f8e.SimpleData)>,
      _isc.getType<Map<String, (int, _i68e2f8e.SimpleData)>>,
      _isc.getType<(int, _i68e2f8e.SimpleData)>,
      _isc.getType<Map<String, (int, _i68e2f8e.SimpleData)?>>,
      _isc.getType<(int, _i68e2f8e.SimpleData)?>,
      _isc.getType<Map<(String, int), (int, _i68e2f8e.SimpleData)>>,
      _isc.getType<(String, int)>,
      _isc.getType<(int, _i68e2f8e.SimpleData)>,
      _isc.getType<(String, int)>,
      _isc.getType<Map<String, List<Set<(int,)>>>>,
      _isc.getType<List<Set<(int,)>>>,
      _isc.getType<(int,)>,
      _isc.getType<(int,)>,
      _isc.getType<Set<List<Map<String, (int,)>>>>,
      _isc.getType<List<Map<String, (int,)>>>,
      _isc.getType<Map<String, (int,)>>,
      _isc.getType<(int,)>,
      _isc.getType<(int,)>,
      _isc.getType<(int,)>,
      _isc.getType<({(_i68e2f8e.SimpleData, double) namedSubRecord})>,
      _isc.getType<(_i68e2f8e.SimpleData, double)>,
      _isc.getType<({(_i68e2f8e.SimpleData, double)? namedSubRecord})>,
      _isc.getType<(_i68e2f8e.SimpleData, double)?>,
      _isc.getType<
        ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})
      >,
      _isc.getType<
        List<((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})>
      >,
      _isc.getType<
        ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})
      >,
      _isc.getType<
        List<((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?>
      >,
      _isc.getType<
        ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
      >,
      _isc.getType<
        List<((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?>?
      >,
      _isc.getType<
        ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
      >,
      _isc.getType<
        ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
      >,
      _isc.getType<(int?, _i89s5423.ProjectStreamingClass?)>,
      _isc.getType<Set<Set<int>>>,
      _isc.getType<Set<List<int>>>,
      _isc.getType<Set<int>?>,
      _isc.getType<Set<Set<int>?>>,
      _isc.getType<Set<int>?>,
      _isc.getType<Set<Set<int>>?>,
      _isc.getType<Set<int?>>,
      _isc.getType<Set<int?>?>,
      _isc.getType<Set<double>>,
      _isc.getType<Set<double?>>,
      _isc.getType<Set<bool>>,
      _isc.getType<Set<bool?>>,
      _isc.getType<Set<String>>,
      _isc.getType<Set<String?>>,
      _isc.getType<Set<DateTime>>,
      _isc.getType<Set<DateTime?>>,
      _isc.getType<Set<_idt.ByteData>>,
      _isc.getType<Set<_idt.ByteData?>>,
      _isc.getType<Set<_i68e2f8e.SimpleData?>>,
      _isc.getType<Set<Duration>>,
      _isc.getType<Set<Duration?>>,
      _isc.getType<List<_izst1ldh.Types>>,
      _isc.getType<(String, (int, bool))>,
      _isc.getType<(int, bool)>,
      _isc.getType<List<(String, (int, bool))>>,
      _isc.getType<(String, (int, bool))>,
      _isc.getType<
        (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )
      >,
      _isc.getType<
        (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData})
      >,
      _isc.getType<List<(String, int)>>,
      _isc.getType<(String, int)>,
      _isc.getType<
        (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )?
      >,
      _isc.getType<(String, int)>,
      _isc.getType<List<(String, int)>?>,
      _isc.getType<(String, int)>,
      _isc.getType<(int, String)>,
      _isc.getType<(_i89s5423.ModuleClass,)?>,
      _isc.getType<(bool,)?>,
      _isc.getType<(_i7liykk2.TestEnumStringified,)?>,
      _isc.getType<(_i7liykk2.TestEnumStringified,)>,
      _isc.getType<List<(_i7liykk2.TestEnumStringified,)>?>,
      _isc.getType<(_i7liykk2.TestEnumStringified,)>,
      _isc.getType<(_i7liykk2.TestEnumStringified,)>,
      _isc.getType<(_il5sr7xc.Nullability,)?>,
      _isc.getType<({_i7liykk2.TestEnumStringified value})?>,
      _isc.getType<({_i7liykk2.TestEnumStringified value})>,
      _isc.getType<List<({_i7liykk2.TestEnumStringified value})>?>,
      _isc.getType<({_i7liykk2.TestEnumStringified value})>,
      _isc.getType<({_i7liykk2.TestEnumStringified value})>,
      _isc.getType<({_i89s5423.ModuleClass value})?>,
      _isc.getType<({_il5sr7xc.Nullability value})?>,
      _isc.getType<(String, {Uri? optionalUri})?>,
      _isc.getType<(int,)>,
      _isc.getType<List<(int,)>?>,
      _isc.getType<(int,)>,
      _isc.getType<(int,)?>,
      _isc.getType<List<(int,)?>?>,
      _isc.getType<(int,)?>,
      _isc.getType<(_ionapfu9.TestEnum,)>,
      _isc.getType<List<(_ionapfu9.TestEnum,)>?>,
      _isc.getType<(_ionapfu9.TestEnum,)>,
      _isc.getType<(_ionapfu9.TestEnum,)>,
      _isc.getType<(String,)>,
      _isc.getType<Map<(String,), String>?>,
      _isc.getType<(String,)>,
      _isc.getType<(String,)>,
      _isc.getType<(String,)>,
      _isc.getType<Map<String, (String,)>?>,
      _isc.getType<(String,)>,
      _isc.getType<(String,)?>,
      _isc.getType<Map<String, (String,)?>?>,
      _isc.getType<(String,)?>,
      _isc.getType<(String,)?>,
      _isc.getType<(String,)?>,
      _isc.getType<Map<(String,)?, String>?>,
      _isc.getType<(String,)?>,
      _isc.getType<(double,)?>,
      _isc.getType<(DateTime,)?>,
      _isc.getType<(_idt.ByteData,)?>,
      _isc.getType<(Duration,)?>,
      _isc.getType<(_isc.UuidValue,)?>,
      _isc.getType<(Uri,)?>,
      _isc.getType<(BigInt,)?>,
      _isc.getType<(_ionapfu9.TestEnum,)?>,
      _isc.getType<(List<int>,)?>,
      _isc.getType<(Map<int, int>,)?>,
      _isc.getType<(Set<int>,)?>,
      _isc.getType<(_i0zisc0t.SimpleData,)?>,
      _isc.getType<({_i0zisc0t.SimpleData namedModel})?>,
      _isc.getType<(_i0zisc0t.SimpleData, {_i0zisc0t.SimpleData namedModel})?>,
      _isc.getType<((int, String), {(int, String) namedNestedRecord})?>,
      _isc.getType<
        (
          (List<(_i0zisc0t.SimpleData,)>,), {
          (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
          namedNestedRecord,
        })?
      >,
      _isc.getType<(List<(_i0zisc0t.SimpleData,)>,)>,
      _isc.getType<List<(_i0zisc0t.SimpleData,)>>,
      _isc.getType<(_i0zisc0t.SimpleData,)>,
      _isc.getType<(_i0zisc0t.SimpleData,)>,
      _isc.getType<(_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)>,
      _isc.getType<(int,)>,
      _isc.getType<Set<(int,)>?>,
      _isc.getType<(int,)>,
      _isc.getType<(int,)?>,
      _isc.getType<Set<(int,)?>?>,
      _isc.getType<(int,)?>,
      _isc.getType<_ilwf0zl1.CustomClass>,
      _isc.getType<_ilwf0zl1.CustomClass2>,
      _isc.getType<_ilwf0zl1.ProtocolCustomClass>,
      _isc.getType<_ilwf0zl1.ExternalCustomClass>,
      _isc.getType<_ilwf0zl1.FreezedCustomClass>,
      _isc.getType<_ilwf0zl1.CustomClass?>,
      _isc.getType<_ilwf0zl1.CustomClass2?>,
      _isc.getType<_ilwf0zl1.CustomClassWithoutProtocolSerialization?>,
      _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerialization?>,
      _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerializationMethod?>,
      _isc.getType<_ilwf0zl1.ProtocolCustomClass?>,
      _isc.getType<_ilwf0zl1.ExternalCustomClass?>,
      _isc.getType<_ilwf0zl1.FreezedCustomClass?>,
      _isc.getType<List<_i68e2f8e.SimpleData>?>,
      _isc.getType<(String, _itefpq8v.PolymorphicParent)>,
      _isc.getType<(int?,)?>,
      _isc.getType<
        ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
      >,
      _isc.getType<
        List<((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?>?
      >,
      _isc.getType<
        ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
      >,
      _isc.getType<(int?, _i89s5423.ProjectStreamingClass?)>,
      _isc.getType<
        (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )
      >,
      _isc.getType<(String, int)>,
      _isc.getType<
        (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )?
      >,
      _isc.getType<(String, int)>,
      _isc.getType<List<(String, int)>?>,
      _isc.getType<(String, int)>,
    ],
    modules: const [
      _i312scxx.Protocol.new,
      _i89s5423.Protocol.new,
      _iyerxm0e.Protocol.new,
      _ilwf0zl1.Protocol.new,
    ],
    classNames: const [
      'CustomClass',
      'CustomClass2',
      'CustomClassWithoutProtocolSerialization',
      'CustomClassWithProtocolSerialization',
      'CustomClassWithProtocolSerializationMethod',
      'ProtocolCustomClass',
      'ExternalCustomClass',
      'FreezedCustomClass',
      'ByIndexEnumWithNameValue',
      'ByNameEnumWithNameValue',
      'CourseUuid',
      'EnrollmentInt',
      'StudentUuid',
      'ArenaUuid',
      'PlayerUuid',
      'TeamInt',
      'CommentInt',
      'CustomerInt',
      'OrderUuid',
      'AddressUuid',
      'CitizenInt',
      'CompanyUuid',
      'TownInt',
      'ChangedIdTypeSelf',
      'CustomIdRelated',
      'DateTimeIdDefaultModel',
      'DateTimeIdDefaultPersist',
      'DateTimeIdModel',
      'DurationIdModel',
      'IntIdModel',
      'StringIdModel',
      'StringIdBase',
      'UuidIdModel',
      'BigIntDefault',
      'BigIntDefaultMix',
      'BigIntDefaultModel',
      'BigIntDefaultPersist',
      'BoolDefault',
      'BoolDefaultMix',
      'BoolDefaultModel',
      'BoolDefaultPersist',
      'DateTimeDefault',
      'DateTimeDefaultMix',
      'DateTimeDefaultModel',
      'DateTimeDefaultPersist',
      'DoubleDefault',
      'DoubleDefaultMix',
      'DoubleDefaultModel',
      'DoubleDefaultPersist',
      'DurationDefault',
      'DurationDefaultMix',
      'DurationDefaultModel',
      'DurationDefaultPersist',
      'EnumDefault',
      'EnumDefaultMix',
      'EnumDefaultModel',
      'EnumDefaultPersist',
      'ByIndexEnum',
      'ByNameEnum',
      'DefaultValueEnum',
      'DefaultException',
      'IntDefault',
      'IntDefaultMix',
      'IntDefaultModel',
      'IntDefaultPersist',
      'StringDefault',
      'StringDefaultMix',
      'StringDefaultModel',
      'StringDefaultPersist',
      'UriDefault',
      'UriDefaultMix',
      'UriDefaultModel',
      'UriDefaultPersist',
      'UuidDefault',
      'UuidDefaultMix',
      'UuidDefaultModel',
      'UuidDefaultPersist',
      'DeferrableRelationInitiallyDeferred',
      'DeferrableRelationInitiallyImmediate',
      'DeferrableRelationParent',
      'EmptyModel',
      'EmptyModelRelationItem',
      'EmptyModelWithTable',
      'RelationEmptyModel',
      'ExceptionDetail',
      'ExceptionWithData',
      'ExceptionWithModelList',
      'ChildClassExplicitColumn',
      'NonTableParentClass',
      'ModifiedColumnName',
      'Department',
      'Employee',
      'Contractor',
      'Service',
      'TableWithExplicitColumnName',
      'ImmutableChildObject',
      'ImmutableChildObjectWithNoAdditionalFields',
      'ImmutableObject',
      'ImmutableObjectWithImmutableObject',
      'ImmutableObjectWithList',
      'ImmutableObjectWithMap',
      'ImmutableObjectWithMultipleFields',
      'ImmutableObjectWithNoFields',
      'ImmutableObjectWithRecord',
      'ImmutableObjectWithTable',
      'ImmutableObjectWithTwentyFields',
      'ChildClass',
      'ChildWithDefault',
      'ChildClassWithoutId',
      'ExtendedAppException',
      'BaseAppException',
      'NotFoundException',
      'ValidationException',
      'ParentClass',
      'GrandparentClass',
      'ParentClassWithoutId',
      'GrandparentClassWithId',
      'ChildEntity',
      'BaseEntity',
      'ParentEntity',
      'NonServerOnlyParentClass',
      'ParentWithDefault',
      'PolymorphicGrandChild',
      'PolymorphicChild',
      'PolymorphicChildContainer',
      'ModulePolymorphicChildContainer',
      'SimilarButNotParent',
      'PolymorphicParent',
      'UnrelatedToPolymorphism',
      'SealedGrandChild',
      'SealedChild',
      'SealedChildOnlyRequired',
      'SealedListChild',
      'SealedListItem',
      'SealedOtherChild',
      'CityWithLongTableName',
      'OrganizationWithLongTableName',
      'PersonWithLongTableName',
      'MaxFieldName',
      'LongImplicitIdField',
      'LongImplicitIdFieldCollection',
      'RelationToMultipleMaxFieldName',
      'UserNote',
      'UserNoteCollection',
      'UserNoteCollectionWithALongName',
      'UserNoteWithALongName',
      'MultipleMaxFieldName',
      'City',
      'Organization',
      'Person',
      'BleedChild',
      'BleedRoot',
      'FkRelationCompany',
      'FkRelationEmployee',
      'FkRelationOffice',
      'GeneratedRelationCompany',
      'GeneratedRelationEmployee',
      'GeneratedRelationOffice',
      'Course',
      'Enrollment',
      'Student',
      'ObjectUser',
      'ParentUser',
      'Arena',
      'Player',
      'Team',
      'Comment',
      'Customer',
      'Book',
      'Chapter',
      'Order',
      'Address',
      'Citizen',
      'Company',
      'Town',
      'Blocking',
      'Member',
      'Cat',
      'Post',
      'ModuleDatatype',
      'MyFeatureModel',
      'MyTriggerType',
      'Nullability',
      'NullsDistinctData',
      'ObjectFieldPersist',
      'ObjectFieldScopes',
      'ObjectWithBit',
      'ObjectWithByteData',
      'ObjectWithCustomClass',
      'ObjectWithDuration',
      'ObjectWithDynamic',
      'ObjectWithEnum',
      'ObjectWithEnumEnhanced',
      'ObjectWithGeographyGeometryCollection',
      'ObjectWithGeographyLineString',
      'ObjectWithGeographyPoint',
      'ObjectWithGeographyPolygon',
      'ObjectWithHalfVector',
      'ObjectWithIndex',
      'ObjectWithJsonb',
      'ObjectWithJsonbClassLevel',
      'ObjectWithMaps',
      'ObjectWithNullableCustomClass',
      'ObjectWithObject',
      'ObjectWithParent',
      'ObjectWithSealedClass',
      'ObjectWithSealedException',
      'ObjectWithSelfParent',
      'ObjectWithSparseVector',
      'ObjectWithTrgm',
      'ObjectWithUuid',
      'ObjectWithVector',
      'Record',
      'RelatedUniqueData',
      'ExceptionWithRequiredField',
      'ModelWithRequiredField',
      'ScopeNoneFields',
      'ScopeServerOnlyFieldChild',
      'ScopeServerOnlyField',
      'DefaultServerOnlyClass',
      'DefaultServerOnlyEnum',
      'NotServerOnlyClass',
      'NotServerOnlyEnum',
      'ServerOnlyClassField',
      'ServerOnlyDefault',
      'SessionAuthInfo',
      'SharedModelContainer',
      'SharedModelSubclass',
      'SimpleData',
      'SimpleDataList',
      'SimpleDataMap',
      'SimpleDataObject',
      'SimpleDateTime',
      'ModelInSubfolder',
      'TestEnum',
      'TestEnumDefaultSerialization',
      'TestEnumEnhanced',
      'TestEnumEnhancedByName',
      'TestEnumStringified',
      'Types',
      'TypesList',
      'TypesMap',
      'TypesRecord',
      'TypesSet',
      'TypesSetRequired',
      'UniqueData',
      'UniqueDataWithNonPersist',
      'UpsertTestModel',
      'List<int>',
      'List<SimpleData>',
      'List<serverpod_auth.UserInfo>',
      'List<SimpleData>?',
      'List<SimpleData?>',
      'Set<int>',
      'Set<SimpleData>',
      'List<Set<SimpleData>>',
      '(String,PolymorphicParent)',
      '(int?,)?',
      'List<((int,String),{(SimpleData,double) namedSubRecord})?>?',
      '(int?,serverpod_test_module.ProjectStreamingClass?)',
      '(String,(Map<String,int>,{bool flag,SimpleData simpleData}))',
      'List<(String,int)>',
      '(String,(Map<String,int>,{bool flag,SimpleData simpleData}))?',
      'List<(String,int)>?',
    ],
  );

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

    if (t == _ihs9bjzx.ByIndexEnumWithNameValue) {
      return _ihs9bjzx.ByIndexEnumWithNameValue.fromJson(data) as T;
    }
    if (t == _iwdug2n0.ByNameEnumWithNameValue) {
      return _iwdug2n0.ByNameEnumWithNameValue.fromJson(data) as T;
    }
    if (t == _ik6ri27s.CourseUuid) {
      return _ik6ri27s.CourseUuid.fromJson(data) as T;
    }
    if (t == _icdgc05t.EnrollmentInt) {
      return _icdgc05t.EnrollmentInt.fromJson(data) as T;
    }
    if (t == _ibrjea6w.StudentUuid) {
      return _ibrjea6w.StudentUuid.fromJson(data) as T;
    }
    if (t == _isj7c5mo.ArenaUuid) {
      return _isj7c5mo.ArenaUuid.fromJson(data) as T;
    }
    if (t == _ivdpnfmj.PlayerUuid) {
      return _ivdpnfmj.PlayerUuid.fromJson(data) as T;
    }
    if (t == _ivehlt2f.TeamInt) {
      return _ivehlt2f.TeamInt.fromJson(data) as T;
    }
    if (t == _i3jtpxta.CommentInt) {
      return _i3jtpxta.CommentInt.fromJson(data) as T;
    }
    if (t == _iimgofmw.CustomerInt) {
      return _iimgofmw.CustomerInt.fromJson(data) as T;
    }
    if (t == _iywnby31.OrderUuid) {
      return _iywnby31.OrderUuid.fromJson(data) as T;
    }
    if (t == _ifwqt4rb.AddressUuid) {
      return _ifwqt4rb.AddressUuid.fromJson(data) as T;
    }
    if (t == _idhvg1zk.CitizenInt) {
      return _idhvg1zk.CitizenInt.fromJson(data) as T;
    }
    if (t == _i5vwm04a.CompanyUuid) {
      return _i5vwm04a.CompanyUuid.fromJson(data) as T;
    }
    if (t == _iu7osokh.TownInt) {
      return _iu7osokh.TownInt.fromJson(data) as T;
    }
    if (t == _ixc9sah8.ChangedIdTypeSelf) {
      return _ixc9sah8.ChangedIdTypeSelf.fromJson(data) as T;
    }
    if (t == _i0xynk61.CustomIdRelated) {
      return _i0xynk61.CustomIdRelated.fromJson(data) as T;
    }
    if (t == _ifrvxa90.DateTimeIdDefaultModel) {
      return _ifrvxa90.DateTimeIdDefaultModel.fromJson(data) as T;
    }
    if (t == _ihp4odw2.DateTimeIdDefaultPersist) {
      return _ihp4odw2.DateTimeIdDefaultPersist.fromJson(data) as T;
    }
    if (t == _iczrutgt.DateTimeIdModel) {
      return _iczrutgt.DateTimeIdModel.fromJson(data) as T;
    }
    if (t == _ipaqbs0q.DurationIdModel) {
      return _ipaqbs0q.DurationIdModel.fromJson(data) as T;
    }
    if (t == _irx335o3.IntIdModel) {
      return _irx335o3.IntIdModel.fromJson(data) as T;
    }
    if (t == _izy2ul2j.StringIdModel) {
      return _izy2ul2j.StringIdModel.fromJson(data) as T;
    }
    if (t == _i9zz7sfv.StringIdBase) {
      return _i9zz7sfv.StringIdBase.fromJson(data) as T;
    }
    if (t == _iqx2n66g.UuidIdModel) {
      return _iqx2n66g.UuidIdModel.fromJson(data) as T;
    }
    if (t == _icrmubzc.BigIntDefault) {
      return _icrmubzc.BigIntDefault.fromJson(data) as T;
    }
    if (t == _i1xsun18.BigIntDefaultMix) {
      return _i1xsun18.BigIntDefaultMix.fromJson(data) as T;
    }
    if (t == _i332rqur.BigIntDefaultModel) {
      return _i332rqur.BigIntDefaultModel.fromJson(data) as T;
    }
    if (t == _ia4nw21o.BigIntDefaultPersist) {
      return _ia4nw21o.BigIntDefaultPersist.fromJson(data) as T;
    }
    if (t == _ilirabmz.BoolDefault) {
      return _ilirabmz.BoolDefault.fromJson(data) as T;
    }
    if (t == _iwhzartq.BoolDefaultMix) {
      return _iwhzartq.BoolDefaultMix.fromJson(data) as T;
    }
    if (t == _izvr7tnf.BoolDefaultModel) {
      return _izvr7tnf.BoolDefaultModel.fromJson(data) as T;
    }
    if (t == _i135uugo.BoolDefaultPersist) {
      return _i135uugo.BoolDefaultPersist.fromJson(data) as T;
    }
    if (t == _iro0mlkq.DateTimeDefault) {
      return _iro0mlkq.DateTimeDefault.fromJson(data) as T;
    }
    if (t == _igjm2894.DateTimeDefaultMix) {
      return _igjm2894.DateTimeDefaultMix.fromJson(data) as T;
    }
    if (t == _ivkcoq83.DateTimeDefaultModel) {
      return _ivkcoq83.DateTimeDefaultModel.fromJson(data) as T;
    }
    if (t == _iaqar0o9.DateTimeDefaultPersist) {
      return _iaqar0o9.DateTimeDefaultPersist.fromJson(data) as T;
    }
    if (t == _izu05ym4.DoubleDefault) {
      return _izu05ym4.DoubleDefault.fromJson(data) as T;
    }
    if (t == _iou6kksr.DoubleDefaultMix) {
      return _iou6kksr.DoubleDefaultMix.fromJson(data) as T;
    }
    if (t == _i9xv7g6i.DoubleDefaultModel) {
      return _i9xv7g6i.DoubleDefaultModel.fromJson(data) as T;
    }
    if (t == _iynhhcdw.DoubleDefaultPersist) {
      return _iynhhcdw.DoubleDefaultPersist.fromJson(data) as T;
    }
    if (t == _ixvw8l6s.DurationDefault) {
      return _ixvw8l6s.DurationDefault.fromJson(data) as T;
    }
    if (t == _ialx1ytx.DurationDefaultMix) {
      return _ialx1ytx.DurationDefaultMix.fromJson(data) as T;
    }
    if (t == _i5aouk9m.DurationDefaultModel) {
      return _i5aouk9m.DurationDefaultModel.fromJson(data) as T;
    }
    if (t == _ij5e1q2b.DurationDefaultPersist) {
      return _ij5e1q2b.DurationDefaultPersist.fromJson(data) as T;
    }
    if (t == _ihqxpva2.EnumDefault) {
      return _ihqxpva2.EnumDefault.fromJson(data) as T;
    }
    if (t == _iyezrrxn.EnumDefaultMix) {
      return _iyezrrxn.EnumDefaultMix.fromJson(data) as T;
    }
    if (t == _iw4wb1ju.EnumDefaultModel) {
      return _iw4wb1ju.EnumDefaultModel.fromJson(data) as T;
    }
    if (t == _i0p9yn0v.EnumDefaultPersist) {
      return _i0p9yn0v.EnumDefaultPersist.fromJson(data) as T;
    }
    if (t == _i4ekvn16.ByIndexEnum) {
      return _i4ekvn16.ByIndexEnum.fromJson(data) as T;
    }
    if (t == _ihrgmscf.ByNameEnum) {
      return _ihrgmscf.ByNameEnum.fromJson(data) as T;
    }
    if (t == _iirkfcfb.DefaultValueEnum) {
      return _iirkfcfb.DefaultValueEnum.fromJson(data) as T;
    }
    if (t == _iv40kyzq.DefaultException) {
      return _iv40kyzq.DefaultException.fromJson(data) as T;
    }
    if (t == _i8t3u1nx.IntDefault) {
      return _i8t3u1nx.IntDefault.fromJson(data) as T;
    }
    if (t == _iummzlp0.IntDefaultMix) {
      return _iummzlp0.IntDefaultMix.fromJson(data) as T;
    }
    if (t == _i4rypx08.IntDefaultModel) {
      return _i4rypx08.IntDefaultModel.fromJson(data) as T;
    }
    if (t == _imhmhhwa.IntDefaultPersist) {
      return _imhmhhwa.IntDefaultPersist.fromJson(data) as T;
    }
    if (t == _i4d8z6ds.StringDefault) {
      return _i4d8z6ds.StringDefault.fromJson(data) as T;
    }
    if (t == _iu6k5fkj.StringDefaultMix) {
      return _iu6k5fkj.StringDefaultMix.fromJson(data) as T;
    }
    if (t == _ihmqo6od.StringDefaultModel) {
      return _ihmqo6od.StringDefaultModel.fromJson(data) as T;
    }
    if (t == _ih6giyf6.StringDefaultPersist) {
      return _ih6giyf6.StringDefaultPersist.fromJson(data) as T;
    }
    if (t == _i2y701qf.UriDefault) {
      return _i2y701qf.UriDefault.fromJson(data) as T;
    }
    if (t == _iib8h1yl.UriDefaultMix) {
      return _iib8h1yl.UriDefaultMix.fromJson(data) as T;
    }
    if (t == _i1to0y5o.UriDefaultModel) {
      return _i1to0y5o.UriDefaultModel.fromJson(data) as T;
    }
    if (t == _isi15w9f.UriDefaultPersist) {
      return _isi15w9f.UriDefaultPersist.fromJson(data) as T;
    }
    if (t == _ihsadwhl.UuidDefault) {
      return _ihsadwhl.UuidDefault.fromJson(data) as T;
    }
    if (t == _ignwr848.UuidDefaultMix) {
      return _ignwr848.UuidDefaultMix.fromJson(data) as T;
    }
    if (t == _i15gwzho.UuidDefaultModel) {
      return _i15gwzho.UuidDefaultModel.fromJson(data) as T;
    }
    if (t == _i2v866bf.UuidDefaultPersist) {
      return _i2v866bf.UuidDefaultPersist.fromJson(data) as T;
    }
    if (t == _io8dlrxh.DeferrableRelationInitiallyDeferred) {
      return _io8dlrxh.DeferrableRelationInitiallyDeferred.fromJson(data) as T;
    }
    if (t == _inmfeda2.DeferrableRelationInitiallyImmediate) {
      return _inmfeda2.DeferrableRelationInitiallyImmediate.fromJson(data) as T;
    }
    if (t == _izxfibiy.DeferrableRelationParent) {
      return _izxfibiy.DeferrableRelationParent.fromJson(data) as T;
    }
    if (t == _i9l9xrkt.EmptyModel) {
      return _i9l9xrkt.EmptyModel.fromJson(data) as T;
    }
    if (t == _ikufh0vd.EmptyModelRelationItem) {
      return _ikufh0vd.EmptyModelRelationItem.fromJson(data) as T;
    }
    if (t == _iw4y4x6s.EmptyModelWithTable) {
      return _iw4y4x6s.EmptyModelWithTable.fromJson(data) as T;
    }
    if (t == _iy7bezig.RelationEmptyModel) {
      return _iy7bezig.RelationEmptyModel.fromJson(data) as T;
    }
    if (t == _i1vx2qjs.ExceptionDetail) {
      return _i1vx2qjs.ExceptionDetail.fromJson(data) as T;
    }
    if (t == _is77lrdb.ExceptionWithData) {
      return _is77lrdb.ExceptionWithData.fromJson(data) as T;
    }
    if (t == _ihvnwbvd.ExceptionWithModelList) {
      return _ihvnwbvd.ExceptionWithModelList.fromJson(data) as T;
    }
    if (t == _ikh95zxc.ChildClassExplicitColumn) {
      return _ikh95zxc.ChildClassExplicitColumn.fromJson(data) as T;
    }
    if (t == _i1y2idkw.NonTableParentClass) {
      return _i1y2idkw.NonTableParentClass.fromJson(data) as T;
    }
    if (t == _i7hqkfn7.ModifiedColumnName) {
      return _i7hqkfn7.ModifiedColumnName.fromJson(data) as T;
    }
    if (t == _ix2lcsu0.Department) {
      return _ix2lcsu0.Department.fromJson(data) as T;
    }
    if (t == _ixlcmx78.Employee) {
      return _ixlcmx78.Employee.fromJson(data) as T;
    }
    if (t == _iw4adtsk.Contractor) {
      return _iw4adtsk.Contractor.fromJson(data) as T;
    }
    if (t == _i83a3u3u.Service) {
      return _i83a3u3u.Service.fromJson(data) as T;
    }
    if (t == _iox92era.TableWithExplicitColumnName) {
      return _iox92era.TableWithExplicitColumnName.fromJson(data) as T;
    }
    if (t == _isas41s9.ImmutableChildObject) {
      return _isas41s9.ImmutableChildObject.fromJson(data) as T;
    }
    if (t == _i8ali8rk.ImmutableChildObjectWithNoAdditionalFields) {
      return _i8ali8rk.ImmutableChildObjectWithNoAdditionalFields.fromJson(data)
          as T;
    }
    if (t == _ib4436rb.ImmutableObject) {
      return _ib4436rb.ImmutableObject.fromJson(data) as T;
    }
    if (t == _i5o8gk0d.ImmutableObjectWithImmutableObject) {
      return _i5o8gk0d.ImmutableObjectWithImmutableObject.fromJson(data) as T;
    }
    if (t == _ifcovr71.ImmutableObjectWithList) {
      return _ifcovr71.ImmutableObjectWithList.fromJson(data) as T;
    }
    if (t == _i7chvx7t.ImmutableObjectWithMap) {
      return _i7chvx7t.ImmutableObjectWithMap.fromJson(data) as T;
    }
    if (t == _ijpel12b.ImmutableObjectWithMultipleFields) {
      return _ijpel12b.ImmutableObjectWithMultipleFields.fromJson(data) as T;
    }
    if (t == _im6ib46o.ImmutableObjectWithNoFields) {
      return _im6ib46o.ImmutableObjectWithNoFields.fromJson(data) as T;
    }
    if (t == _iz0jdatm.ImmutableObjectWithRecord) {
      return _iz0jdatm.ImmutableObjectWithRecord.fromJson(data) as T;
    }
    if (t == _ij73d01s.ImmutableObjectWithTable) {
      return _ij73d01s.ImmutableObjectWithTable.fromJson(data) as T;
    }
    if (t == _i6bj8wy3.ImmutableObjectWithTwentyFields) {
      return _i6bj8wy3.ImmutableObjectWithTwentyFields.fromJson(data) as T;
    }
    if (t == _ix35kamj.ChildClass) {
      return _ix35kamj.ChildClass.fromJson(data) as T;
    }
    if (t == _ibdvdtnv.ChildWithDefault) {
      return _ibdvdtnv.ChildWithDefault.fromJson(data) as T;
    }
    if (t == _i57yjwwl.ChildClassWithoutId) {
      return _i57yjwwl.ChildClassWithoutId.fromJson(data) as T;
    }
    if (t == _i4ydso50.ExtendedAppException) {
      return _i4ydso50.ExtendedAppException.fromJson(data) as T;
    }
    if (t == _iw7pve41.BaseAppException) {
      return _iw7pve41.BaseAppException.fromJson(data) as T;
    }
    if (t == _iaxkp5y4.NotFoundException) {
      return _iaxkp5y4.NotFoundException.fromJson(data) as T;
    }
    if (t == _iaxkp5y4.ValidationException) {
      return _iaxkp5y4.ValidationException.fromJson(data) as T;
    }
    if (t == _io7upog0.ParentClass) {
      return _io7upog0.ParentClass.fromJson(data) as T;
    }
    if (t == _i5sz4l10.GrandparentClass) {
      return _i5sz4l10.GrandparentClass.fromJson(data) as T;
    }
    if (t == _ijexcijb.ParentClassWithoutId) {
      return _ijexcijb.ParentClassWithoutId.fromJson(data) as T;
    }
    if (t == _iolet7jc.GrandparentClassWithId) {
      return _iolet7jc.GrandparentClassWithId.fromJson(data) as T;
    }
    if (t == _i2aipqpt.ChildEntity) {
      return _i2aipqpt.ChildEntity.fromJson(data) as T;
    }
    if (t == _i9odpwsh.BaseEntity) {
      return _i9odpwsh.BaseEntity.fromJson(data) as T;
    }
    if (t == _ir6jlp3k.ParentEntity) {
      return _ir6jlp3k.ParentEntity.fromJson(data) as T;
    }
    if (t == _igefthms.NonServerOnlyParentClass) {
      return _igefthms.NonServerOnlyParentClass.fromJson(data) as T;
    }
    if (t == _iitvxe69.ParentWithDefault) {
      return _iitvxe69.ParentWithDefault.fromJson(data) as T;
    }
    if (t == _ipndfib1.PolymorphicGrandChild) {
      return _ipndfib1.PolymorphicGrandChild.fromJson(data) as T;
    }
    if (t == _i11uofdz.PolymorphicChild) {
      return _i11uofdz.PolymorphicChild.fromJson(data) as T;
    }
    if (t == _iqb6eppn.PolymorphicChildContainer) {
      return _iqb6eppn.PolymorphicChildContainer.fromJson(data) as T;
    }
    if (t == _iw07om20.ModulePolymorphicChildContainer) {
      return _iw07om20.ModulePolymorphicChildContainer.fromJson(data) as T;
    }
    if (t == _icfkf6u0.SimilarButNotParent) {
      return _icfkf6u0.SimilarButNotParent.fromJson(data) as T;
    }
    if (t == _i5oq3fsk.PolymorphicParent) {
      return _i5oq3fsk.PolymorphicParent.fromJson(data) as T;
    }
    if (t == _ih2dgm3r.UnrelatedToPolymorphism) {
      return _ih2dgm3r.UnrelatedToPolymorphism.fromJson(data) as T;
    }
    if (t == _ij7m744x.SealedGrandChild) {
      return _ij7m744x.SealedGrandChild.fromJson(data) as T;
    }
    if (t == _ij7m744x.SealedChild) {
      return _ij7m744x.SealedChild.fromJson(data) as T;
    }
    if (t == _iwv9x21d.SealedChildOnlyRequired) {
      return _iwv9x21d.SealedChildOnlyRequired.fromJson(data) as T;
    }
    if (t == _iot07lpq.SealedListChild) {
      return _iot07lpq.SealedListChild.fromJson(data) as T;
    }
    if (t == _i620t4p6.SealedListItem) {
      return _i620t4p6.SealedListItem.fromJson(data) as T;
    }
    if (t == _ij7m744x.SealedOtherChild) {
      return _ij7m744x.SealedOtherChild.fromJson(data) as T;
    }
    if (t == _iycanyn2.CityWithLongTableName) {
      return _iycanyn2.CityWithLongTableName.fromJson(data) as T;
    }
    if (t == _ifbzwpkm.OrganizationWithLongTableName) {
      return _ifbzwpkm.OrganizationWithLongTableName.fromJson(data) as T;
    }
    if (t == _iy2gklrg.PersonWithLongTableName) {
      return _iy2gklrg.PersonWithLongTableName.fromJson(data) as T;
    }
    if (t == _i37b4f1x.MaxFieldName) {
      return _i37b4f1x.MaxFieldName.fromJson(data) as T;
    }
    if (t == _ilm8ux21.LongImplicitIdField) {
      return _ilm8ux21.LongImplicitIdField.fromJson(data) as T;
    }
    if (t == _i5zyye9l.LongImplicitIdFieldCollection) {
      return _i5zyye9l.LongImplicitIdFieldCollection.fromJson(data) as T;
    }
    if (t == _irdava0x.RelationToMultipleMaxFieldName) {
      return _irdava0x.RelationToMultipleMaxFieldName.fromJson(data) as T;
    }
    if (t == _i14q426c.UserNote) {
      return _i14q426c.UserNote.fromJson(data) as T;
    }
    if (t == _i0cmztzz.UserNoteCollection) {
      return _i0cmztzz.UserNoteCollection.fromJson(data) as T;
    }
    if (t == _ivgcl1bh.UserNoteCollectionWithALongName) {
      return _ivgcl1bh.UserNoteCollectionWithALongName.fromJson(data) as T;
    }
    if (t == _i7zqea9a.UserNoteWithALongName) {
      return _i7zqea9a.UserNoteWithALongName.fromJson(data) as T;
    }
    if (t == _ify1vf7h.MultipleMaxFieldName) {
      return _ify1vf7h.MultipleMaxFieldName.fromJson(data) as T;
    }
    if (t == _i0i33txy.City) {
      return _i0i33txy.City.fromJson(data) as T;
    }
    if (t == _iffzpgud.Organization) {
      return _iffzpgud.Organization.fromJson(data) as T;
    }
    if (t == _i9x7ls0c.Person) {
      return _i9x7ls0c.Person.fromJson(data) as T;
    }
    if (t == _iepu1h7u.BleedChild) {
      return _iepu1h7u.BleedChild.fromJson(data) as T;
    }
    if (t == _ipkncx5k.BleedRoot) {
      return _ipkncx5k.BleedRoot.fromJson(data) as T;
    }
    if (t == _icno6wzp.FkRelationCompany) {
      return _icno6wzp.FkRelationCompany.fromJson(data) as T;
    }
    if (t == _is64bt6d.FkRelationEmployee) {
      return _is64bt6d.FkRelationEmployee.fromJson(data) as T;
    }
    if (t == _iu6o6gsh.FkRelationOffice) {
      return _iu6o6gsh.FkRelationOffice.fromJson(data) as T;
    }
    if (t == _ilvqc6dx.GeneratedRelationCompany) {
      return _ilvqc6dx.GeneratedRelationCompany.fromJson(data) as T;
    }
    if (t == _i3ralext.GeneratedRelationEmployee) {
      return _i3ralext.GeneratedRelationEmployee.fromJson(data) as T;
    }
    if (t == _isfv2yco.GeneratedRelationOffice) {
      return _isfv2yco.GeneratedRelationOffice.fromJson(data) as T;
    }
    if (t == _iy2buo88.Course) {
      return _iy2buo88.Course.fromJson(data) as T;
    }
    if (t == _i8v11x6h.Enrollment) {
      return _i8v11x6h.Enrollment.fromJson(data) as T;
    }
    if (t == _ig5mtn0e.Student) {
      return _ig5mtn0e.Student.fromJson(data) as T;
    }
    if (t == _ian3gu05.ObjectUser) {
      return _ian3gu05.ObjectUser.fromJson(data) as T;
    }
    if (t == _i1h6ufx7.ParentUser) {
      return _i1h6ufx7.ParentUser.fromJson(data) as T;
    }
    if (t == _ikwieien.Arena) {
      return _ikwieien.Arena.fromJson(data) as T;
    }
    if (t == _ip8wmh4s.Player) {
      return _ip8wmh4s.Player.fromJson(data) as T;
    }
    if (t == _ifa5hwxy.Team) {
      return _ifa5hwxy.Team.fromJson(data) as T;
    }
    if (t == _ii7cxuye.Comment) {
      return _ii7cxuye.Comment.fromJson(data) as T;
    }
    if (t == _i1nwi4iv.Customer) {
      return _i1nwi4iv.Customer.fromJson(data) as T;
    }
    if (t == _if51mnnb.Book) {
      return _if51mnnb.Book.fromJson(data) as T;
    }
    if (t == _itdsc4u0.Chapter) {
      return _itdsc4u0.Chapter.fromJson(data) as T;
    }
    if (t == _is5jy3ez.Order) {
      return _is5jy3ez.Order.fromJson(data) as T;
    }
    if (t == _i6uupgbr.Address) {
      return _i6uupgbr.Address.fromJson(data) as T;
    }
    if (t == _igeuyxnu.Citizen) {
      return _igeuyxnu.Citizen.fromJson(data) as T;
    }
    if (t == _if6srpch.Company) {
      return _if6srpch.Company.fromJson(data) as T;
    }
    if (t == _igjnmbwc.Town) {
      return _igjnmbwc.Town.fromJson(data) as T;
    }
    if (t == _ic5jbe8i.Blocking) {
      return _ic5jbe8i.Blocking.fromJson(data) as T;
    }
    if (t == _ijj92mp1.Member) {
      return _ijj92mp1.Member.fromJson(data) as T;
    }
    if (t == _ib9keugy.Cat) {
      return _ib9keugy.Cat.fromJson(data) as T;
    }
    if (t == _iyh1zt5l.Post) {
      return _iyh1zt5l.Post.fromJson(data) as T;
    }
    if (t == _ikm3lhvl.ModuleDatatype) {
      return _ikm3lhvl.ModuleDatatype.fromJson(data) as T;
    }
    if (t == _i6x889hl.MyFeatureModel) {
      return _i6x889hl.MyFeatureModel.fromJson(data) as T;
    }
    if (t == _i47v6vne.MyTriggerType) {
      return _i47v6vne.MyTriggerType.fromJson(data) as T;
    }
    if (t == _il5sr7xc.Nullability) {
      return _il5sr7xc.Nullability.fromJson(data) as T;
    }
    if (t == _iz2gvrid.NullsDistinctData) {
      return _iz2gvrid.NullsDistinctData.fromJson(data) as T;
    }
    if (t == _i9ffbppf.ObjectFieldPersist) {
      return _i9ffbppf.ObjectFieldPersist.fromJson(data) as T;
    }
    if (t == _iahgl0he.ObjectFieldScopes) {
      return _iahgl0he.ObjectFieldScopes.fromJson(data) as T;
    }
    if (t == _ioxr67zo.ObjectWithBit) {
      return _ioxr67zo.ObjectWithBit.fromJson(data) as T;
    }
    if (t == _iz58zhle.ObjectWithByteData) {
      return _iz58zhle.ObjectWithByteData.fromJson(data) as T;
    }
    if (t == _i6zp404a.ObjectWithCustomClass) {
      return _i6zp404a.ObjectWithCustomClass.fromJson(data) as T;
    }
    if (t == _ijtijns8.ObjectWithDuration) {
      return _ijtijns8.ObjectWithDuration.fromJson(data) as T;
    }
    if (t == _i9hzn3wb.ObjectWithDynamic) {
      return _i9hzn3wb.ObjectWithDynamic.fromJson(data) as T;
    }
    if (t == _ip2vqluy.ObjectWithEnum) {
      return _ip2vqluy.ObjectWithEnum.fromJson(data) as T;
    }
    if (t == _iwdrmoge.ObjectWithEnumEnhanced) {
      return _iwdrmoge.ObjectWithEnumEnhanced.fromJson(data) as T;
    }
    if (t == _io7bb4tk.ObjectWithGeographyGeometryCollection) {
      return _io7bb4tk.ObjectWithGeographyGeometryCollection.fromJson(data)
          as T;
    }
    if (t == _icdfatkc.ObjectWithGeographyLineString) {
      return _icdfatkc.ObjectWithGeographyLineString.fromJson(data) as T;
    }
    if (t == _i2wdw9b4.ObjectWithGeographyPoint) {
      return _i2wdw9b4.ObjectWithGeographyPoint.fromJson(data) as T;
    }
    if (t == _ignhorhm.ObjectWithGeographyPolygon) {
      return _ignhorhm.ObjectWithGeographyPolygon.fromJson(data) as T;
    }
    if (t == _iy6ksgxz.ObjectWithHalfVector) {
      return _iy6ksgxz.ObjectWithHalfVector.fromJson(data) as T;
    }
    if (t == _inemzov5.ObjectWithIndex) {
      return _inemzov5.ObjectWithIndex.fromJson(data) as T;
    }
    if (t == _ihyvenpw.ObjectWithJsonb) {
      return _ihyvenpw.ObjectWithJsonb.fromJson(data) as T;
    }
    if (t == _i4p0t2g0.ObjectWithJsonbClassLevel) {
      return _i4p0t2g0.ObjectWithJsonbClassLevel.fromJson(data) as T;
    }
    if (t == _i26q9u41.ObjectWithMaps) {
      return _i26q9u41.ObjectWithMaps.fromJson(data) as T;
    }
    if (t == _i2qtgitl.ObjectWithNullableCustomClass) {
      return _i2qtgitl.ObjectWithNullableCustomClass.fromJson(data) as T;
    }
    if (t == _i4hr2e9p.ObjectWithObject) {
      return _i4hr2e9p.ObjectWithObject.fromJson(data) as T;
    }
    if (t == _io0t3u2c.ObjectWithParent) {
      return _io0t3u2c.ObjectWithParent.fromJson(data) as T;
    }
    if (t == _im4j7lpz.ObjectWithSealedClass) {
      return _im4j7lpz.ObjectWithSealedClass.fromJson(data) as T;
    }
    if (t == _itdevv9e.ObjectWithSealedException) {
      return _itdevv9e.ObjectWithSealedException.fromJson(data) as T;
    }
    if (t == _ihluvkmz.ObjectWithSelfParent) {
      return _ihluvkmz.ObjectWithSelfParent.fromJson(data) as T;
    }
    if (t == _i8t20dyr.ObjectWithSparseVector) {
      return _i8t20dyr.ObjectWithSparseVector.fromJson(data) as T;
    }
    if (t == _imx80w87.ObjectWithTrgm) {
      return _imx80w87.ObjectWithTrgm.fromJson(data) as T;
    }
    if (t == _iusk9w05.ObjectWithUuid) {
      return _iusk9w05.ObjectWithUuid.fromJson(data) as T;
    }
    if (t == _itmc4j9i.ObjectWithVector) {
      return _itmc4j9i.ObjectWithVector.fromJson(data) as T;
    }
    if (t == _ificmsie.Record) {
      return _ificmsie.Record.fromJson(data) as T;
    }
    if (t == _i2aw39a6.RelatedUniqueData) {
      return _i2aw39a6.RelatedUniqueData.fromJson(data) as T;
    }
    if (t == _iiggggl6.ExceptionWithRequiredField) {
      return _iiggggl6.ExceptionWithRequiredField.fromJson(data) as T;
    }
    if (t == _iv7egjxb.ModelWithRequiredField) {
      return _iv7egjxb.ModelWithRequiredField.fromJson(data) as T;
    }
    if (t == _ixhyrkj6.ScopeNoneFields) {
      return _ixhyrkj6.ScopeNoneFields.fromJson(data) as T;
    }
    if (t == _igfnl8bc.ScopeServerOnlyFieldChild) {
      return _igfnl8bc.ScopeServerOnlyFieldChild.fromJson(data) as T;
    }
    if (t == _it7f5mv0.ScopeServerOnlyField) {
      return _it7f5mv0.ScopeServerOnlyField.fromJson(data) as T;
    }
    if (t == _i8lxkh3j.DefaultServerOnlyClass) {
      return _i8lxkh3j.DefaultServerOnlyClass.fromJson(data) as T;
    }
    if (t == _i96dkulb.DefaultServerOnlyEnum) {
      return _i96dkulb.DefaultServerOnlyEnum.fromJson(data) as T;
    }
    if (t == _ilb1g1z5.NotServerOnlyClass) {
      return _ilb1g1z5.NotServerOnlyClass.fromJson(data) as T;
    }
    if (t == _ik117x9c.NotServerOnlyEnum) {
      return _ik117x9c.NotServerOnlyEnum.fromJson(data) as T;
    }
    if (t == _izzkyevr.ServerOnlyClassField) {
      return _izzkyevr.ServerOnlyClassField.fromJson(data) as T;
    }
    if (t == _iy81tiee.ServerOnlyDefault) {
      return _iy81tiee.ServerOnlyDefault.fromJson(data) as T;
    }
    if (t == _iz7kinop.SessionAuthInfo) {
      return _iz7kinop.SessionAuthInfo.fromJson(data) as T;
    }
    if (t == _icmi6q0i.SharedModelContainer) {
      return _icmi6q0i.SharedModelContainer.fromJson(data) as T;
    }
    if (t == _iu5vt3uc.SharedModelSubclass) {
      return _iu5vt3uc.SharedModelSubclass.fromJson(data) as T;
    }
    if (t == _i0zisc0t.SimpleData) {
      return _i0zisc0t.SimpleData.fromJson(data) as T;
    }
    if (t == _iyexv7xa.SimpleDataList) {
      return _iyexv7xa.SimpleDataList.fromJson(data) as T;
    }
    if (t == _iu6b143l.SimpleDataMap) {
      return _iu6b143l.SimpleDataMap.fromJson(data) as T;
    }
    if (t == _ikkvbzqw.SimpleDataObject) {
      return _ikkvbzqw.SimpleDataObject.fromJson(data) as T;
    }
    if (t == _i1duz4kf.SimpleDateTime) {
      return _i1duz4kf.SimpleDateTime.fromJson(data) as T;
    }
    if (t == _il2trryf.ModelInSubfolder) {
      return _il2trryf.ModelInSubfolder.fromJson(data) as T;
    }
    if (t == _ionapfu9.TestEnum) {
      return _ionapfu9.TestEnum.fromJson(data) as T;
    }
    if (t == _icplrpi3.TestEnumDefaultSerialization) {
      return _icplrpi3.TestEnumDefaultSerialization.fromJson(data) as T;
    }
    if (t == _it39smib.TestEnumEnhanced) {
      return _it39smib.TestEnumEnhanced.fromJson(data) as T;
    }
    if (t == _izw460bh.TestEnumEnhancedByName) {
      return _izw460bh.TestEnumEnhancedByName.fromJson(data) as T;
    }
    if (t == _i7liykk2.TestEnumStringified) {
      return _i7liykk2.TestEnumStringified.fromJson(data) as T;
    }
    if (t == _iwxwszsz.Types) {
      return _iwxwszsz.Types.fromJson(data) as T;
    }
    if (t == _irfb5ten.TypesList) {
      return _irfb5ten.TypesList.fromJson(data) as T;
    }
    if (t == _i81vljk7.TypesMap) {
      return _i81vljk7.TypesMap.fromJson(data) as T;
    }
    if (t == _irmygd7t.TypesRecord) {
      return _irmygd7t.TypesRecord.fromJson(data) as T;
    }
    if (t == _iiutqksg.TypesSet) {
      return _iiutqksg.TypesSet.fromJson(data) as T;
    }
    if (t == _ir494j8f.TypesSetRequired) {
      return _ir494j8f.TypesSetRequired.fromJson(data) as T;
    }
    if (t == _iufhyrjh.UniqueData) {
      return _iufhyrjh.UniqueData.fromJson(data) as T;
    }
    if (t == _ip8yzqii.UniqueDataWithNonPersist) {
      return _ip8yzqii.UniqueDataWithNonPersist.fromJson(data) as T;
    }
    if (t == _iwbeyn4p.UpsertTestModel) {
      return _iwbeyn4p.UpsertTestModel.fromJson(data) as T;
    }
    if (t == _isc.getType<_ihs9bjzx.ByIndexEnumWithNameValue?>()) {
      return (data != null
              ? _ihs9bjzx.ByIndexEnumWithNameValue.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iwdug2n0.ByNameEnumWithNameValue?>()) {
      return (data != null
              ? _iwdug2n0.ByNameEnumWithNameValue.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ik6ri27s.CourseUuid?>()) {
      return (data != null ? _ik6ri27s.CourseUuid.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icdgc05t.EnrollmentInt?>()) {
      return (data != null ? _icdgc05t.EnrollmentInt.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ibrjea6w.StudentUuid?>()) {
      return (data != null ? _ibrjea6w.StudentUuid.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isj7c5mo.ArenaUuid?>()) {
      return (data != null ? _isj7c5mo.ArenaUuid.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivdpnfmj.PlayerUuid?>()) {
      return (data != null ? _ivdpnfmj.PlayerUuid.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivehlt2f.TeamInt?>()) {
      return (data != null ? _ivehlt2f.TeamInt.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3jtpxta.CommentInt?>()) {
      return (data != null ? _i3jtpxta.CommentInt.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iimgofmw.CustomerInt?>()) {
      return (data != null ? _iimgofmw.CustomerInt.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iywnby31.OrderUuid?>()) {
      return (data != null ? _iywnby31.OrderUuid.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifwqt4rb.AddressUuid?>()) {
      return (data != null ? _ifwqt4rb.AddressUuid.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idhvg1zk.CitizenInt?>()) {
      return (data != null ? _idhvg1zk.CitizenInt.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5vwm04a.CompanyUuid?>()) {
      return (data != null ? _i5vwm04a.CompanyUuid.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iu7osokh.TownInt?>()) {
      return (data != null ? _iu7osokh.TownInt.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixc9sah8.ChangedIdTypeSelf?>()) {
      return (data != null ? _ixc9sah8.ChangedIdTypeSelf.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0xynk61.CustomIdRelated?>()) {
      return (data != null ? _i0xynk61.CustomIdRelated.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ifrvxa90.DateTimeIdDefaultModel?>()) {
      return (data != null
              ? _ifrvxa90.DateTimeIdDefaultModel.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ihp4odw2.DateTimeIdDefaultPersist?>()) {
      return (data != null
              ? _ihp4odw2.DateTimeIdDefaultPersist.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iczrutgt.DateTimeIdModel?>()) {
      return (data != null ? _iczrutgt.DateTimeIdModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ipaqbs0q.DurationIdModel?>()) {
      return (data != null ? _ipaqbs0q.DurationIdModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irx335o3.IntIdModel?>()) {
      return (data != null ? _irx335o3.IntIdModel.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izy2ul2j.StringIdModel?>()) {
      return (data != null ? _izy2ul2j.StringIdModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9zz7sfv.StringIdBase?>()) {
      return (data != null ? _i9zz7sfv.StringIdBase.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iqx2n66g.UuidIdModel?>()) {
      return (data != null ? _iqx2n66g.UuidIdModel.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icrmubzc.BigIntDefault?>()) {
      return (data != null ? _icrmubzc.BigIntDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1xsun18.BigIntDefaultMix?>()) {
      return (data != null ? _i1xsun18.BigIntDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i332rqur.BigIntDefaultModel?>()) {
      return (data != null ? _i332rqur.BigIntDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ia4nw21o.BigIntDefaultPersist?>()) {
      return (data != null
              ? _ia4nw21o.BigIntDefaultPersist.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ilirabmz.BoolDefault?>()) {
      return (data != null ? _ilirabmz.BoolDefault.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwhzartq.BoolDefaultMix?>()) {
      return (data != null ? _iwhzartq.BoolDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izvr7tnf.BoolDefaultModel?>()) {
      return (data != null ? _izvr7tnf.BoolDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i135uugo.BoolDefaultPersist?>()) {
      return (data != null ? _i135uugo.BoolDefaultPersist.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iro0mlkq.DateTimeDefault?>()) {
      return (data != null ? _iro0mlkq.DateTimeDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_igjm2894.DateTimeDefaultMix?>()) {
      return (data != null ? _igjm2894.DateTimeDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ivkcoq83.DateTimeDefaultModel?>()) {
      return (data != null
              ? _ivkcoq83.DateTimeDefaultModel.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iaqar0o9.DateTimeDefaultPersist?>()) {
      return (data != null
              ? _iaqar0o9.DateTimeDefaultPersist.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_izu05ym4.DoubleDefault?>()) {
      return (data != null ? _izu05ym4.DoubleDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iou6kksr.DoubleDefaultMix?>()) {
      return (data != null ? _iou6kksr.DoubleDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9xv7g6i.DoubleDefaultModel?>()) {
      return (data != null ? _i9xv7g6i.DoubleDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iynhhcdw.DoubleDefaultPersist?>()) {
      return (data != null
              ? _iynhhcdw.DoubleDefaultPersist.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixvw8l6s.DurationDefault?>()) {
      return (data != null ? _ixvw8l6s.DurationDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ialx1ytx.DurationDefaultMix?>()) {
      return (data != null ? _ialx1ytx.DurationDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5aouk9m.DurationDefaultModel?>()) {
      return (data != null
              ? _i5aouk9m.DurationDefaultModel.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ij5e1q2b.DurationDefaultPersist?>()) {
      return (data != null
              ? _ij5e1q2b.DurationDefaultPersist.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ihqxpva2.EnumDefault?>()) {
      return (data != null ? _ihqxpva2.EnumDefault.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyezrrxn.EnumDefaultMix?>()) {
      return (data != null ? _iyezrrxn.EnumDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iw4wb1ju.EnumDefaultModel?>()) {
      return (data != null ? _iw4wb1ju.EnumDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0p9yn0v.EnumDefaultPersist?>()) {
      return (data != null ? _i0p9yn0v.EnumDefaultPersist.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4ekvn16.ByIndexEnum?>()) {
      return (data != null ? _i4ekvn16.ByIndexEnum.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihrgmscf.ByNameEnum?>()) {
      return (data != null ? _ihrgmscf.ByNameEnum.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iirkfcfb.DefaultValueEnum?>()) {
      return (data != null ? _iirkfcfb.DefaultValueEnum.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iv40kyzq.DefaultException?>()) {
      return (data != null ? _iv40kyzq.DefaultException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8t3u1nx.IntDefault?>()) {
      return (data != null ? _i8t3u1nx.IntDefault.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iummzlp0.IntDefaultMix?>()) {
      return (data != null ? _iummzlp0.IntDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4rypx08.IntDefaultModel?>()) {
      return (data != null ? _i4rypx08.IntDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_imhmhhwa.IntDefaultPersist?>()) {
      return (data != null ? _imhmhhwa.IntDefaultPersist.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4d8z6ds.StringDefault?>()) {
      return (data != null ? _i4d8z6ds.StringDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu6k5fkj.StringDefaultMix?>()) {
      return (data != null ? _iu6k5fkj.StringDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihmqo6od.StringDefaultModel?>()) {
      return (data != null ? _ihmqo6od.StringDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ih6giyf6.StringDefaultPersist?>()) {
      return (data != null
              ? _ih6giyf6.StringDefaultPersist.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i2y701qf.UriDefault?>()) {
      return (data != null ? _i2y701qf.UriDefault.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iib8h1yl.UriDefaultMix?>()) {
      return (data != null ? _iib8h1yl.UriDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1to0y5o.UriDefaultModel?>()) {
      return (data != null ? _i1to0y5o.UriDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_isi15w9f.UriDefaultPersist?>()) {
      return (data != null ? _isi15w9f.UriDefaultPersist.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihsadwhl.UuidDefault?>()) {
      return (data != null ? _ihsadwhl.UuidDefault.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ignwr848.UuidDefaultMix?>()) {
      return (data != null ? _ignwr848.UuidDefaultMix.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i15gwzho.UuidDefaultModel?>()) {
      return (data != null ? _i15gwzho.UuidDefaultModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2v866bf.UuidDefaultPersist?>()) {
      return (data != null ? _i2v866bf.UuidDefaultPersist.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_io8dlrxh.DeferrableRelationInitiallyDeferred?>()) {
      return (data != null
              ? _io8dlrxh.DeferrableRelationInitiallyDeferred.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_inmfeda2.DeferrableRelationInitiallyImmediate?>()) {
      return (data != null
              ? _inmfeda2.DeferrableRelationInitiallyImmediate.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_izxfibiy.DeferrableRelationParent?>()) {
      return (data != null
              ? _izxfibiy.DeferrableRelationParent.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i9l9xrkt.EmptyModel?>()) {
      return (data != null ? _i9l9xrkt.EmptyModel.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikufh0vd.EmptyModelRelationItem?>()) {
      return (data != null
              ? _ikufh0vd.EmptyModelRelationItem.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw4y4x6s.EmptyModelWithTable?>()) {
      return (data != null
              ? _iw4y4x6s.EmptyModelWithTable.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iy7bezig.RelationEmptyModel?>()) {
      return (data != null ? _iy7bezig.RelationEmptyModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1vx2qjs.ExceptionDetail?>()) {
      return (data != null ? _i1vx2qjs.ExceptionDetail.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_is77lrdb.ExceptionWithData?>()) {
      return (data != null ? _is77lrdb.ExceptionWithData.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihvnwbvd.ExceptionWithModelList?>()) {
      return (data != null
              ? _ihvnwbvd.ExceptionWithModelList.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ikh95zxc.ChildClassExplicitColumn?>()) {
      return (data != null
              ? _ikh95zxc.ChildClassExplicitColumn.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i1y2idkw.NonTableParentClass?>()) {
      return (data != null
              ? _i1y2idkw.NonTableParentClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i7hqkfn7.ModifiedColumnName?>()) {
      return (data != null ? _i7hqkfn7.ModifiedColumnName.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ix2lcsu0.Department?>()) {
      return (data != null ? _ix2lcsu0.Department.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixlcmx78.Employee?>()) {
      return (data != null ? _ixlcmx78.Employee.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iw4adtsk.Contractor?>()) {
      return (data != null ? _iw4adtsk.Contractor.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i83a3u3u.Service?>()) {
      return (data != null ? _i83a3u3u.Service.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iox92era.TableWithExplicitColumnName?>()) {
      return (data != null
              ? _iox92era.TableWithExplicitColumnName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_isas41s9.ImmutableChildObject?>()) {
      return (data != null
              ? _isas41s9.ImmutableChildObject.fromJson(data)
              : null)
          as T;
    }
    if (t ==
        _isc.getType<_i8ali8rk.ImmutableChildObjectWithNoAdditionalFields?>()) {
      return (data != null
              ? _i8ali8rk.ImmutableChildObjectWithNoAdditionalFields.fromJson(
                  data,
                )
              : null)
          as T;
    }
    if (t == _isc.getType<_ib4436rb.ImmutableObject?>()) {
      return (data != null ? _ib4436rb.ImmutableObject.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5o8gk0d.ImmutableObjectWithImmutableObject?>()) {
      return (data != null
              ? _i5o8gk0d.ImmutableObjectWithImmutableObject.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ifcovr71.ImmutableObjectWithList?>()) {
      return (data != null
              ? _ifcovr71.ImmutableObjectWithList.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i7chvx7t.ImmutableObjectWithMap?>()) {
      return (data != null
              ? _i7chvx7t.ImmutableObjectWithMap.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ijpel12b.ImmutableObjectWithMultipleFields?>()) {
      return (data != null
              ? _ijpel12b.ImmutableObjectWithMultipleFields.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_im6ib46o.ImmutableObjectWithNoFields?>()) {
      return (data != null
              ? _im6ib46o.ImmutableObjectWithNoFields.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iz0jdatm.ImmutableObjectWithRecord?>()) {
      return (data != null
              ? _iz0jdatm.ImmutableObjectWithRecord.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ij73d01s.ImmutableObjectWithTable?>()) {
      return (data != null
              ? _ij73d01s.ImmutableObjectWithTable.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i6bj8wy3.ImmutableObjectWithTwentyFields?>()) {
      return (data != null
              ? _i6bj8wy3.ImmutableObjectWithTwentyFields.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ix35kamj.ChildClass?>()) {
      return (data != null ? _ix35kamj.ChildClass.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ibdvdtnv.ChildWithDefault?>()) {
      return (data != null ? _ibdvdtnv.ChildWithDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i57yjwwl.ChildClassWithoutId?>()) {
      return (data != null
              ? _i57yjwwl.ChildClassWithoutId.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i4ydso50.ExtendedAppException?>()) {
      return (data != null
              ? _i4ydso50.ExtendedAppException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw7pve41.BaseAppException?>()) {
      return (data != null ? _iw7pve41.BaseAppException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iaxkp5y4.NotFoundException?>()) {
      return (data != null ? _iaxkp5y4.NotFoundException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iaxkp5y4.ValidationException?>()) {
      return (data != null
              ? _iaxkp5y4.ValidationException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_io7upog0.ParentClass?>()) {
      return (data != null ? _io7upog0.ParentClass.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5sz4l10.GrandparentClass?>()) {
      return (data != null ? _i5sz4l10.GrandparentClass.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijexcijb.ParentClassWithoutId?>()) {
      return (data != null
              ? _ijexcijb.ParentClassWithoutId.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iolet7jc.GrandparentClassWithId?>()) {
      return (data != null
              ? _iolet7jc.GrandparentClassWithId.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i2aipqpt.ChildEntity?>()) {
      return (data != null ? _i2aipqpt.ChildEntity.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9odpwsh.BaseEntity?>()) {
      return (data != null ? _i9odpwsh.BaseEntity.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ir6jlp3k.ParentEntity?>()) {
      return (data != null ? _ir6jlp3k.ParentEntity.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igefthms.NonServerOnlyParentClass?>()) {
      return (data != null
              ? _igefthms.NonServerOnlyParentClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iitvxe69.ParentWithDefault?>()) {
      return (data != null ? _iitvxe69.ParentWithDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ipndfib1.PolymorphicGrandChild?>()) {
      return (data != null
              ? _ipndfib1.PolymorphicGrandChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i11uofdz.PolymorphicChild?>()) {
      return (data != null ? _i11uofdz.PolymorphicChild.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iqb6eppn.PolymorphicChildContainer?>()) {
      return (data != null
              ? _iqb6eppn.PolymorphicChildContainer.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw07om20.ModulePolymorphicChildContainer?>()) {
      return (data != null
              ? _iw07om20.ModulePolymorphicChildContainer.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_icfkf6u0.SimilarButNotParent?>()) {
      return (data != null
              ? _icfkf6u0.SimilarButNotParent.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i5oq3fsk.PolymorphicParent?>()) {
      return (data != null ? _i5oq3fsk.PolymorphicParent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ih2dgm3r.UnrelatedToPolymorphism?>()) {
      return (data != null
              ? _ih2dgm3r.UnrelatedToPolymorphism.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ij7m744x.SealedGrandChild?>()) {
      return (data != null ? _ij7m744x.SealedGrandChild.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ij7m744x.SealedChild?>()) {
      return (data != null ? _ij7m744x.SealedChild.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwv9x21d.SealedChildOnlyRequired?>()) {
      return (data != null
              ? _iwv9x21d.SealedChildOnlyRequired.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iot07lpq.SealedListChild?>()) {
      return (data != null ? _iot07lpq.SealedListChild.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i620t4p6.SealedListItem?>()) {
      return (data != null ? _i620t4p6.SealedListItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ij7m744x.SealedOtherChild?>()) {
      return (data != null ? _ij7m744x.SealedOtherChild.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iycanyn2.CityWithLongTableName?>()) {
      return (data != null
              ? _iycanyn2.CityWithLongTableName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ifbzwpkm.OrganizationWithLongTableName?>()) {
      return (data != null
              ? _ifbzwpkm.OrganizationWithLongTableName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iy2gklrg.PersonWithLongTableName?>()) {
      return (data != null
              ? _iy2gklrg.PersonWithLongTableName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i37b4f1x.MaxFieldName?>()) {
      return (data != null ? _i37b4f1x.MaxFieldName.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilm8ux21.LongImplicitIdField?>()) {
      return (data != null
              ? _ilm8ux21.LongImplicitIdField.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i5zyye9l.LongImplicitIdFieldCollection?>()) {
      return (data != null
              ? _i5zyye9l.LongImplicitIdFieldCollection.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_irdava0x.RelationToMultipleMaxFieldName?>()) {
      return (data != null
              ? _irdava0x.RelationToMultipleMaxFieldName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i14q426c.UserNote?>()) {
      return (data != null ? _i14q426c.UserNote.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0cmztzz.UserNoteCollection?>()) {
      return (data != null ? _i0cmztzz.UserNoteCollection.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ivgcl1bh.UserNoteCollectionWithALongName?>()) {
      return (data != null
              ? _ivgcl1bh.UserNoteCollectionWithALongName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i7zqea9a.UserNoteWithALongName?>()) {
      return (data != null
              ? _i7zqea9a.UserNoteWithALongName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ify1vf7h.MultipleMaxFieldName?>()) {
      return (data != null
              ? _ify1vf7h.MultipleMaxFieldName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i0i33txy.City?>()) {
      return (data != null ? _i0i33txy.City.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iffzpgud.Organization?>()) {
      return (data != null ? _iffzpgud.Organization.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9x7ls0c.Person?>()) {
      return (data != null ? _i9x7ls0c.Person.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iepu1h7u.BleedChild?>()) {
      return (data != null ? _iepu1h7u.BleedChild.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipkncx5k.BleedRoot?>()) {
      return (data != null ? _ipkncx5k.BleedRoot.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icno6wzp.FkRelationCompany?>()) {
      return (data != null ? _icno6wzp.FkRelationCompany.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_is64bt6d.FkRelationEmployee?>()) {
      return (data != null ? _is64bt6d.FkRelationEmployee.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu6o6gsh.FkRelationOffice?>()) {
      return (data != null ? _iu6o6gsh.FkRelationOffice.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ilvqc6dx.GeneratedRelationCompany?>()) {
      return (data != null
              ? _ilvqc6dx.GeneratedRelationCompany.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i3ralext.GeneratedRelationEmployee?>()) {
      return (data != null
              ? _i3ralext.GeneratedRelationEmployee.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_isfv2yco.GeneratedRelationOffice?>()) {
      return (data != null
              ? _isfv2yco.GeneratedRelationOffice.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iy2buo88.Course?>()) {
      return (data != null ? _iy2buo88.Course.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8v11x6h.Enrollment?>()) {
      return (data != null ? _i8v11x6h.Enrollment.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ig5mtn0e.Student?>()) {
      return (data != null ? _ig5mtn0e.Student.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ian3gu05.ObjectUser?>()) {
      return (data != null ? _ian3gu05.ObjectUser.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1h6ufx7.ParentUser?>()) {
      return (data != null ? _i1h6ufx7.ParentUser.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikwieien.Arena?>()) {
      return (data != null ? _ikwieien.Arena.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ip8wmh4s.Player?>()) {
      return (data != null ? _ip8wmh4s.Player.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifa5hwxy.Team?>()) {
      return (data != null ? _ifa5hwxy.Team.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ii7cxuye.Comment?>()) {
      return (data != null ? _ii7cxuye.Comment.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1nwi4iv.Customer?>()) {
      return (data != null ? _i1nwi4iv.Customer.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_if51mnnb.Book?>()) {
      return (data != null ? _if51mnnb.Book.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_itdsc4u0.Chapter?>()) {
      return (data != null ? _itdsc4u0.Chapter.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_is5jy3ez.Order?>()) {
      return (data != null ? _is5jy3ez.Order.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i6uupgbr.Address?>()) {
      return (data != null ? _i6uupgbr.Address.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igeuyxnu.Citizen?>()) {
      return (data != null ? _igeuyxnu.Citizen.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_if6srpch.Company?>()) {
      return (data != null ? _if6srpch.Company.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igjnmbwc.Town?>()) {
      return (data != null ? _igjnmbwc.Town.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ic5jbe8i.Blocking?>()) {
      return (data != null ? _ic5jbe8i.Blocking.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijj92mp1.Member?>()) {
      return (data != null ? _ijj92mp1.Member.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ib9keugy.Cat?>()) {
      return (data != null ? _ib9keugy.Cat.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyh1zt5l.Post?>()) {
      return (data != null ? _iyh1zt5l.Post.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikm3lhvl.ModuleDatatype?>()) {
      return (data != null ? _ikm3lhvl.ModuleDatatype.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i6x889hl.MyFeatureModel?>()) {
      return (data != null ? _i6x889hl.MyFeatureModel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i47v6vne.MyTriggerType?>()) {
      return (data != null ? _i47v6vne.MyTriggerType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_il5sr7xc.Nullability?>()) {
      return (data != null ? _il5sr7xc.Nullability.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iz2gvrid.NullsDistinctData?>()) {
      return (data != null ? _iz2gvrid.NullsDistinctData.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9ffbppf.ObjectFieldPersist?>()) {
      return (data != null ? _i9ffbppf.ObjectFieldPersist.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iahgl0he.ObjectFieldScopes?>()) {
      return (data != null ? _iahgl0he.ObjectFieldScopes.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ioxr67zo.ObjectWithBit?>()) {
      return (data != null ? _ioxr67zo.ObjectWithBit.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iz58zhle.ObjectWithByteData?>()) {
      return (data != null ? _iz58zhle.ObjectWithByteData.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i6zp404a.ObjectWithCustomClass?>()) {
      return (data != null
              ? _i6zp404a.ObjectWithCustomClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ijtijns8.ObjectWithDuration?>()) {
      return (data != null ? _ijtijns8.ObjectWithDuration.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9hzn3wb.ObjectWithDynamic?>()) {
      return (data != null ? _i9hzn3wb.ObjectWithDynamic.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ip2vqluy.ObjectWithEnum?>()) {
      return (data != null ? _ip2vqluy.ObjectWithEnum.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iwdrmoge.ObjectWithEnumEnhanced?>()) {
      return (data != null
              ? _iwdrmoge.ObjectWithEnumEnhanced.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_io7bb4tk.ObjectWithGeographyGeometryCollection?>()) {
      return (data != null
              ? _io7bb4tk.ObjectWithGeographyGeometryCollection.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_icdfatkc.ObjectWithGeographyLineString?>()) {
      return (data != null
              ? _icdfatkc.ObjectWithGeographyLineString.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i2wdw9b4.ObjectWithGeographyPoint?>()) {
      return (data != null
              ? _i2wdw9b4.ObjectWithGeographyPoint.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ignhorhm.ObjectWithGeographyPolygon?>()) {
      return (data != null
              ? _ignhorhm.ObjectWithGeographyPolygon.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iy6ksgxz.ObjectWithHalfVector?>()) {
      return (data != null
              ? _iy6ksgxz.ObjectWithHalfVector.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_inemzov5.ObjectWithIndex?>()) {
      return (data != null ? _inemzov5.ObjectWithIndex.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihyvenpw.ObjectWithJsonb?>()) {
      return (data != null ? _ihyvenpw.ObjectWithJsonb.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4p0t2g0.ObjectWithJsonbClassLevel?>()) {
      return (data != null
              ? _i4p0t2g0.ObjectWithJsonbClassLevel.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i26q9u41.ObjectWithMaps?>()) {
      return (data != null ? _i26q9u41.ObjectWithMaps.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2qtgitl.ObjectWithNullableCustomClass?>()) {
      return (data != null
              ? _i2qtgitl.ObjectWithNullableCustomClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i4hr2e9p.ObjectWithObject?>()) {
      return (data != null ? _i4hr2e9p.ObjectWithObject.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_io0t3u2c.ObjectWithParent?>()) {
      return (data != null ? _io0t3u2c.ObjectWithParent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_im4j7lpz.ObjectWithSealedClass?>()) {
      return (data != null
              ? _im4j7lpz.ObjectWithSealedClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_itdevv9e.ObjectWithSealedException?>()) {
      return (data != null
              ? _itdevv9e.ObjectWithSealedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ihluvkmz.ObjectWithSelfParent?>()) {
      return (data != null
              ? _ihluvkmz.ObjectWithSelfParent.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i8t20dyr.ObjectWithSparseVector?>()) {
      return (data != null
              ? _i8t20dyr.ObjectWithSparseVector.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_imx80w87.ObjectWithTrgm?>()) {
      return (data != null ? _imx80w87.ObjectWithTrgm.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iusk9w05.ObjectWithUuid?>()) {
      return (data != null ? _iusk9w05.ObjectWithUuid.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_itmc4j9i.ObjectWithVector?>()) {
      return (data != null ? _itmc4j9i.ObjectWithVector.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ificmsie.Record?>()) {
      return (data != null ? _ificmsie.Record.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i2aw39a6.RelatedUniqueData?>()) {
      return (data != null ? _i2aw39a6.RelatedUniqueData.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iiggggl6.ExceptionWithRequiredField?>()) {
      return (data != null
              ? _iiggggl6.ExceptionWithRequiredField.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iv7egjxb.ModelWithRequiredField?>()) {
      return (data != null
              ? _iv7egjxb.ModelWithRequiredField.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixhyrkj6.ScopeNoneFields?>()) {
      return (data != null ? _ixhyrkj6.ScopeNoneFields.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_igfnl8bc.ScopeServerOnlyFieldChild?>()) {
      return (data != null
              ? _igfnl8bc.ScopeServerOnlyFieldChild.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_it7f5mv0.ScopeServerOnlyField?>()) {
      return (data != null
              ? _it7f5mv0.ScopeServerOnlyField.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i8lxkh3j.DefaultServerOnlyClass?>()) {
      return (data != null
              ? _i8lxkh3j.DefaultServerOnlyClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i96dkulb.DefaultServerOnlyEnum?>()) {
      return (data != null
              ? _i96dkulb.DefaultServerOnlyEnum.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ilb1g1z5.NotServerOnlyClass?>()) {
      return (data != null ? _ilb1g1z5.NotServerOnlyClass.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ik117x9c.NotServerOnlyEnum?>()) {
      return (data != null ? _ik117x9c.NotServerOnlyEnum.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izzkyevr.ServerOnlyClassField?>()) {
      return (data != null
              ? _izzkyevr.ServerOnlyClassField.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iy81tiee.ServerOnlyDefault?>()) {
      return (data != null ? _iy81tiee.ServerOnlyDefault.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iz7kinop.SessionAuthInfo?>()) {
      return (data != null ? _iz7kinop.SessionAuthInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_icmi6q0i.SharedModelContainer?>()) {
      return (data != null
              ? _icmi6q0i.SharedModelContainer.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iu5vt3uc.SharedModelSubclass?>()) {
      return (data != null
              ? _iu5vt3uc.SharedModelSubclass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i0zisc0t.SimpleData?>()) {
      return (data != null ? _i0zisc0t.SimpleData.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyexv7xa.SimpleDataList?>()) {
      return (data != null ? _iyexv7xa.SimpleDataList.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu6b143l.SimpleDataMap?>()) {
      return (data != null ? _iu6b143l.SimpleDataMap.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikkvbzqw.SimpleDataObject?>()) {
      return (data != null ? _ikkvbzqw.SimpleDataObject.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1duz4kf.SimpleDateTime?>()) {
      return (data != null ? _i1duz4kf.SimpleDateTime.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_il2trryf.ModelInSubfolder?>()) {
      return (data != null ? _il2trryf.ModelInSubfolder.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ionapfu9.TestEnum?>()) {
      return (data != null ? _ionapfu9.TestEnum.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icplrpi3.TestEnumDefaultSerialization?>()) {
      return (data != null
              ? _icplrpi3.TestEnumDefaultSerialization.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_it39smib.TestEnumEnhanced?>()) {
      return (data != null ? _it39smib.TestEnumEnhanced.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw460bh.TestEnumEnhancedByName?>()) {
      return (data != null
              ? _izw460bh.TestEnumEnhancedByName.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i7liykk2.TestEnumStringified?>()) {
      return (data != null
              ? _i7liykk2.TestEnumStringified.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iwxwszsz.Types?>()) {
      return (data != null ? _iwxwszsz.Types.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irfb5ten.TypesList?>()) {
      return (data != null ? _irfb5ten.TypesList.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i81vljk7.TypesMap?>()) {
      return (data != null ? _i81vljk7.TypesMap.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irmygd7t.TypesRecord?>()) {
      return (data != null ? _irmygd7t.TypesRecord.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iiutqksg.TypesSet?>()) {
      return (data != null ? _iiutqksg.TypesSet.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ir494j8f.TypesSetRequired?>()) {
      return (data != null ? _ir494j8f.TypesSetRequired.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iufhyrjh.UniqueData?>()) {
      return (data != null ? _iufhyrjh.UniqueData.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ip8yzqii.UniqueDataWithNonPersist?>()) {
      return (data != null
              ? _ip8yzqii.UniqueDataWithNonPersist.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iwbeyn4p.UpsertTestModel?>()) {
      return (data != null ? _iwbeyn4p.UpsertTestModel.fromJson(data) : null)
          as T;
    }
    if (t == List<_icdgc05t.EnrollmentInt>) {
      return (data as List)
              .map((e) => deserialize<_icdgc05t.EnrollmentInt>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_icdgc05t.EnrollmentInt>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_icdgc05t.EnrollmentInt>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ivdpnfmj.PlayerUuid>) {
      return (data as List)
              .map((e) => deserialize<_ivdpnfmj.PlayerUuid>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ivdpnfmj.PlayerUuid>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ivdpnfmj.PlayerUuid>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iywnby31.OrderUuid>) {
      return (data as List)
              .map((e) => deserialize<_iywnby31.OrderUuid>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iywnby31.OrderUuid>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iywnby31.OrderUuid>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i3jtpxta.CommentInt>) {
      return (data as List)
              .map((e) => deserialize<_i3jtpxta.CommentInt>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i3jtpxta.CommentInt>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i3jtpxta.CommentInt>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ixc9sah8.ChangedIdTypeSelf>) {
      return (data as List)
              .map((e) => deserialize<_ixc9sah8.ChangedIdTypeSelf>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ixc9sah8.ChangedIdTypeSelf>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ixc9sah8.ChangedIdTypeSelf>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i0xynk61.CustomIdRelated>) {
      return (data as List)
              .map((e) => deserialize<_i0xynk61.CustomIdRelated>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i0xynk61.CustomIdRelated>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i0xynk61.CustomIdRelated>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ikufh0vd.EmptyModelRelationItem>) {
      return (data as List)
              .map((e) => deserialize<_ikufh0vd.EmptyModelRelationItem>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ikufh0vd.EmptyModelRelationItem>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<_ikufh0vd.EmptyModelRelationItem>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i1vx2qjs.ExceptionDetail>) {
      return (data as List)
              .map((e) => deserialize<_i1vx2qjs.ExceptionDetail>(e))
              .toList()
          as T;
    }
    if (t == List<_ixlcmx78.Employee>) {
      return (data as List)
              .map((e) => deserialize<_ixlcmx78.Employee>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ixlcmx78.Employee>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ixlcmx78.Employee>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
      ) as T;
    }
    if (t == _isc.getType<(int, String)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<String>(data['p'][1]),
      ) as T;
    }
    if (t == List<_i2aipqpt.ChildEntity>) {
      return (data as List)
              .map((e) => deserialize<_i2aipqpt.ChildEntity>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i2aipqpt.ChildEntity>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i2aipqpt.ChildEntity>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i11uofdz.PolymorphicChild>) {
      return (data as List)
              .map((e) => deserialize<_i11uofdz.PolymorphicChild>(e))
              .toList()
          as T;
    }
    if (t == List<_i11uofdz.PolymorphicChild?>) {
      return (data as List)
              .map((e) => deserialize<_i11uofdz.PolymorphicChild?>(e))
              .toList()
          as T;
    }
    if (t == Map<String, _i11uofdz.PolymorphicChild>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i11uofdz.PolymorphicChild>(v),
        ),
      ) as T;
    }
    if (t == Map<String, _i11uofdz.PolymorphicChild?>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i11uofdz.PolymorphicChild?>(v),
        ),
      ) as T;
    }
    if (t == List<_i89s5423.ModulePolymorphicChild>) {
      return (data as List)
              .map((e) => deserialize<_i89s5423.ModulePolymorphicChild>(e))
              .toList()
          as T;
    }
    if (t == Map<String, _i89s5423.ModulePolymorphicChild>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i89s5423.ModulePolymorphicChild>(v),
        ),
      ) as T;
    }
    if (t == List<_i620t4p6.SealedListItem>) {
      return (data as List)
              .map((e) => deserialize<_i620t4p6.SealedListItem>(e))
              .toList()
          as T;
    }
    if (t == List<_iy2gklrg.PersonWithLongTableName>) {
      return (data as List)
              .map((e) => deserialize<_iy2gklrg.PersonWithLongTableName>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iy2gklrg.PersonWithLongTableName>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<_iy2gklrg.PersonWithLongTableName>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ifbzwpkm.OrganizationWithLongTableName>) {
      return (data as List)
              .map(
                (e) => deserialize<_ifbzwpkm.OrganizationWithLongTableName>(e),
              )
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ifbzwpkm.OrganizationWithLongTableName>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) =>
                          deserialize<_ifbzwpkm.OrganizationWithLongTableName>(
                            e,
                          ),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ilm8ux21.LongImplicitIdField>) {
      return (data as List)
              .map((e) => deserialize<_ilm8ux21.LongImplicitIdField>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ilm8ux21.LongImplicitIdField>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ilm8ux21.LongImplicitIdField>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ify1vf7h.MultipleMaxFieldName>) {
      return (data as List)
              .map((e) => deserialize<_ify1vf7h.MultipleMaxFieldName>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ify1vf7h.MultipleMaxFieldName>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ify1vf7h.MultipleMaxFieldName>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i14q426c.UserNote>) {
      return (data as List)
              .map((e) => deserialize<_i14q426c.UserNote>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i14q426c.UserNote>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i14q426c.UserNote>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i7zqea9a.UserNoteWithALongName>) {
      return (data as List)
              .map((e) => deserialize<_i7zqea9a.UserNoteWithALongName>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i7zqea9a.UserNoteWithALongName>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i7zqea9a.UserNoteWithALongName>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i9x7ls0c.Person>) {
      return (data as List)
              .map((e) => deserialize<_i9x7ls0c.Person>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i9x7ls0c.Person>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i9x7ls0c.Person>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iffzpgud.Organization>) {
      return (data as List)
              .map((e) => deserialize<_iffzpgud.Organization>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iffzpgud.Organization>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iffzpgud.Organization>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_is64bt6d.FkRelationEmployee>) {
      return (data as List)
              .map((e) => deserialize<_is64bt6d.FkRelationEmployee>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_is64bt6d.FkRelationEmployee>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_is64bt6d.FkRelationEmployee>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i3ralext.GeneratedRelationEmployee>) {
      return (data as List)
              .map((e) => deserialize<_i3ralext.GeneratedRelationEmployee>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i3ralext.GeneratedRelationEmployee>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) =>
                          deserialize<_i3ralext.GeneratedRelationEmployee>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i8v11x6h.Enrollment>) {
      return (data as List)
              .map((e) => deserialize<_i8v11x6h.Enrollment>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i8v11x6h.Enrollment>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i8v11x6h.Enrollment>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ip8wmh4s.Player>) {
      return (data as List)
              .map((e) => deserialize<_ip8wmh4s.Player>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ip8wmh4s.Player>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ip8wmh4s.Player>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_is5jy3ez.Order>) {
      return (data as List).map((e) => deserialize<_is5jy3ez.Order>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_is5jy3ez.Order>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_is5jy3ez.Order>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_itdsc4u0.Chapter>) {
      return (data as List)
              .map((e) => deserialize<_itdsc4u0.Chapter>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_itdsc4u0.Chapter>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_itdsc4u0.Chapter>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ii7cxuye.Comment>) {
      return (data as List)
              .map((e) => deserialize<_ii7cxuye.Comment>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ii7cxuye.Comment>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ii7cxuye.Comment>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ic5jbe8i.Blocking>) {
      return (data as List)
              .map((e) => deserialize<_ic5jbe8i.Blocking>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ic5jbe8i.Blocking>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ic5jbe8i.Blocking>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ib9keugy.Cat>) {
      return (data as List).map((e) => deserialize<_ib9keugy.Cat>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_ib9keugy.Cat>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ib9keugy.Cat>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i89s5423.ModuleClass>) {
      return (data as List)
              .map((e) => deserialize<_i89s5423.ModuleClass>(e))
              .toList()
          as T;
    }
    if (t == Map<String, _i89s5423.ModuleClass>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i89s5423.ModuleClass>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<(_i89s5423.ModuleClass,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i89s5423.ModuleClass>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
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
    if (t == List<int?>) {
      return (data as List).map((e) => deserialize<int?>(e)).toList() as T;
    }
    if (t == _isc.getType<List<int?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int?>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i0zisc0t.SimpleData>) {
      return (data as List)
              .map((e) => deserialize<_i0zisc0t.SimpleData>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i0zisc0t.SimpleData>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i0zisc0t.SimpleData>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i0zisc0t.SimpleData?>) {
      return (data as List)
              .map((e) => deserialize<_i0zisc0t.SimpleData?>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i0zisc0t.SimpleData?>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i0zisc0t.SimpleData?>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<DateTime>) {
      return (data as List).map((e) => deserialize<DateTime>(e)).toList() as T;
    }
    if (t == _isc.getType<List<DateTime>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<DateTime>(e)).toList()
              : null)
          as T;
    }
    if (t == List<DateTime?>) {
      return (data as List).map((e) => deserialize<DateTime?>(e)).toList() as T;
    }
    if (t == _isc.getType<List<DateTime?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<DateTime?>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_idt.ByteData>) {
      return (data as List).map((e) => deserialize<_idt.ByteData>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_idt.ByteData>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_idt.ByteData>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_idt.ByteData?>) {
      return (data as List).map((e) => deserialize<_idt.ByteData?>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_idt.ByteData?>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_idt.ByteData?>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<Duration>) {
      return (data as List).map((e) => deserialize<Duration>(e)).toList() as T;
    }
    if (t == _isc.getType<List<Duration>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<Duration>(e)).toList()
              : null)
          as T;
    }
    if (t == List<Duration?>) {
      return (data as List).map((e) => deserialize<Duration?>(e)).toList() as T;
    }
    if (t == _isc.getType<List<Duration?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<Duration?>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_isc.UuidValue>) {
      return (data as List).map((e) => deserialize<_isc.UuidValue>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_isc.UuidValue>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_isc.UuidValue>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_isc.UuidValue?>) {
      return (data as List).map((e) => deserialize<_isc.UuidValue?>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_isc.UuidValue?>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_isc.UuidValue?>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, int>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<int>(v)),
                )
              : null)
          as T;
    }
    if (t == Map<String, int?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<int?>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, int?>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<int?>(v)),
                )
              : null)
          as T;
    }
    if (t == _ilwf0zl1.CustomClassWithoutProtocolSerialization) {
      return _ilwf0zl1.CustomClassWithoutProtocolSerialization.fromJson(data)
          as T;
    }
    if (t == _ilwf0zl1.CustomClassWithProtocolSerialization) {
      return _ilwf0zl1.CustomClassWithProtocolSerialization.fromJson(data) as T;
    }
    if (t == _ilwf0zl1.CustomClassWithProtocolSerializationMethod) {
      return _ilwf0zl1.CustomClassWithProtocolSerializationMethod.fromJson(data)
          as T;
    }
    if (t == dynamic) {
      return deserializeDynamicFieldValue(data) as T;
    }
    if (t == List<dynamic>) {
      return (data as List).map((e) => deserialize<dynamic>(e)).toList() as T;
    }
    if (t == Map<String, dynamic>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<dynamic>(v)),
      ) as T;
    }
    if (t == Set<dynamic>) {
      return (data as List).map((e) => deserialize<dynamic>(e)).toSet() as T;
    }
    if (t == Map<dynamic, dynamic>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<dynamic>(e['k']),
            deserialize<dynamic>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == List<_ionapfu9.TestEnum>) {
      return (data as List)
              .map((e) => deserialize<_ionapfu9.TestEnum>(e))
              .toList()
          as T;
    }
    if (t == List<_ionapfu9.TestEnum?>) {
      return (data as List)
              .map((e) => deserialize<_ionapfu9.TestEnum?>(e))
              .toList()
          as T;
    }
    if (t == List<List<_ionapfu9.TestEnum>>) {
      return (data as List)
              .map((e) => deserialize<List<_ionapfu9.TestEnum>>(e))
              .toList()
          as T;
    }
    if (t == List<_it39smib.TestEnumEnhanced>) {
      return (data as List)
              .map((e) => deserialize<_it39smib.TestEnumEnhanced>(e))
              .toList()
          as T;
    }
    if (t == List<_izw460bh.TestEnumEnhancedByName>) {
      return (data as List)
              .map((e) => deserialize<_izw460bh.TestEnumEnhancedByName>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == Map<String, _i0zisc0t.SimpleData>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i0zisc0t.SimpleData>(v),
        ),
      ) as T;
    }
    if (t == Map<String, DateTime>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<DateTime>(v)),
      ) as T;
    }
    if (t == Map<String, _idt.ByteData>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<_idt.ByteData>(v)),
      ) as T;
    }
    if (t == Map<String, Duration>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<Duration>(v)),
      ) as T;
    }
    if (t == Map<String, _isc.UuidValue>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<_isc.UuidValue>(v)),
      ) as T;
    }
    if (t == Map<String, _i0zisc0t.SimpleData?>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i0zisc0t.SimpleData?>(v),
        ),
      ) as T;
    }
    if (t == Map<String, String?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<String?>(v)),
      ) as T;
    }
    if (t == Map<String, DateTime?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<DateTime?>(v)),
      ) as T;
    }
    if (t == Map<String, _idt.ByteData?>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<_idt.ByteData?>(v)),
      ) as T;
    }
    if (t == Map<String, Duration?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<Duration?>(v)),
      ) as T;
    }
    if (t == Map<String, _isc.UuidValue?>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<_isc.UuidValue?>(v)),
      ) as T;
    }
    if (t == Map<int, int>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(deserialize<int>(e['k']), deserialize<int>(e['v'])),
        ),
      ) as T;
    }
    if (t ==
        _isc.getType<_ilwf0zl1.CustomClassWithoutProtocolSerialization?>()) {
      return (data != null
              ? _ilwf0zl1.CustomClassWithoutProtocolSerialization.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerialization?>()) {
      return (data != null
              ? _ilwf0zl1.CustomClassWithProtocolSerialization.fromJson(data)
              : null)
          as T;
    }
    if (t ==
        _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerializationMethod?>()) {
      return (data != null
              ? _ilwf0zl1.CustomClassWithProtocolSerializationMethod.fromJson(
                  data,
                )
              : null)
          as T;
    }
    if (t == List<List<_i0zisc0t.SimpleData>>) {
      return (data as List)
              .map((e) => deserialize<List<_i0zisc0t.SimpleData>>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<List<_i0zisc0t.SimpleData>>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<List<_i0zisc0t.SimpleData>>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, List<List<Map<int, _i0zisc0t.SimpleData>>?>>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<List<List<Map<int, _i0zisc0t.SimpleData>>?>>(v),
        ),
      ) as T;
    }
    if (t == List<List<Map<int, _i0zisc0t.SimpleData>>?>) {
      return (data as List)
              .map((e) => deserialize<List<Map<int, _i0zisc0t.SimpleData>>?>(e))
              .toList()
          as T;
    }
    if (t == List<Map<int, _i0zisc0t.SimpleData>>) {
      return (data as List)
              .map((e) => deserialize<Map<int, _i0zisc0t.SimpleData>>(e))
              .toList()
          as T;
    }
    if (t == Map<int, _i0zisc0t.SimpleData>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<int>(e['k']),
            deserialize<_i0zisc0t.SimpleData>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<List<Map<int, _i0zisc0t.SimpleData>>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<Map<int, _i0zisc0t.SimpleData>>(e))
                    .toList()
              : null)
          as T;
    }
    if (t ==
        _isc
            .getType<
              Map<String, List<List<Map<int, _i0zisc0t.SimpleData>>?>>?
            >()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<List<List<Map<int, _i0zisc0t.SimpleData>>?>>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<List<Map<int, _i0zisc0t.SimpleData>>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<Map<int, _i0zisc0t.SimpleData>>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, Map<int, _i0zisc0t.SimpleData>>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<Map<int, _i0zisc0t.SimpleData>>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<String, Map<int, _i0zisc0t.SimpleData>>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<Map<int, _i0zisc0t.SimpleData>>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == List<_ij7m744x.SealedParent>) {
      return (data as List)
              .map((e) => deserialize<_ij7m744x.SealedParent>(e))
              .toList()
          as T;
    }
    if (t == List<_iaxkp5y4.SealedAppException>) {
      return (data as List)
              .map((e) => deserialize<_iaxkp5y4.SealedAppException>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(bool,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<bool>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == List<_ilwf0zl1.SharedModel>) {
      return (data as List)
              .map((e) => deserialize<_ilwf0zl1.SharedModel>(e))
              .toList()
          as T;
    }
    if (t == List<_ilwf0zl1.SharedModel?>) {
      return (data as List)
              .map((e) => deserialize<_ilwf0zl1.SharedModel?>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ilwf0zl1.SharedModel>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ilwf0zl1.SharedModel>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, _ilwf0zl1.SharedModel>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_ilwf0zl1.SharedModel>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<String, _ilwf0zl1.SharedModel>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_ilwf0zl1.SharedModel>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, _ilwf0zl1.SharedSubclass>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_ilwf0zl1.SharedSubclass>(v),
        ),
      ) as T;
    }
    if (t == Set<_ilwf0zl1.SharedModel>) {
      return (data as List)
              .map((e) => deserialize<_ilwf0zl1.SharedModel>(e))
              .toSet()
          as T;
    }
    if (t == _isc.getType<Set<_ilwf0zl1.SharedModel>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ilwf0zl1.SharedModel>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == List<_i7liykk2.TestEnumStringified>) {
      return (data as List)
              .map((e) => deserialize<_i7liykk2.TestEnumStringified>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i7liykk2.TestEnumStringified>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i7liykk2.TestEnumStringified>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(_i7liykk2.TestEnumStringified,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i7liykk2.TestEnumStringified>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
    }
    if (t == List<(_i7liykk2.TestEnumStringified,)>) {
      return (data as List)
              .map((e) => deserialize<(_i7liykk2.TestEnumStringified,)>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(_i7liykk2.TestEnumStringified,)>()) {
      return (
        deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['p'] as List)[0],
        ),
      ) as T;
    }
    if (t == _isc.getType<List<(_i7liykk2.TestEnumStringified,)>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<(_i7liykk2.TestEnumStringified,)>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(_i7liykk2.TestEnumStringified,)>()) {
      return (
        deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['p'] as List)[0],
        ),
      ) as T;
    }
    if (t == _isc.getType<(_il5sr7xc.Nullability,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_il5sr7xc.Nullability>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
    }
    if (t == _isc.getType<({_i7liykk2.TestEnumStringified value})?>()) {
      return (data == null)
          ? null as T
          : (
              value: deserialize<_i7liykk2.TestEnumStringified>(
                ((data as Map)['n'] as Map)['value'],
              ),
            ) as T;
    }
    if (t == List<({_i7liykk2.TestEnumStringified value})>) {
      return (data as List)
              .map(
                (e) => deserialize<({_i7liykk2.TestEnumStringified value})>(e),
              )
              .toList()
          as T;
    }
    if (t == _isc.getType<({_i7liykk2.TestEnumStringified value})>()) {
      return (
        value: deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['n'] as Map)['value'],
        ),
      ) as T;
    }
    if (t == _isc.getType<List<({_i7liykk2.TestEnumStringified value})>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) =>
                          deserialize<({_i7liykk2.TestEnumStringified value})>(
                            e,
                          ),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<({_i7liykk2.TestEnumStringified value})>()) {
      return (
        value: deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['n'] as Map)['value'],
        ),
      ) as T;
    }
    if (t == _isc.getType<({_i89s5423.ModuleClass value})?>()) {
      return (data == null)
          ? null as T
          : (
              value: deserialize<_i89s5423.ModuleClass>(
                ((data as Map)['n'] as Map)['value'],
              ),
            ) as T;
    }
    if (t == _isc.getType<({_il5sr7xc.Nullability value})?>()) {
      return (data == null)
          ? null as T
          : (
              value: deserialize<_il5sr7xc.Nullability>(
                ((data as Map)['n'] as Map)['value'],
              ),
            ) as T;
    }
    if (t == _isc.getType<Map<int, int>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<int>(e['k']),
                      deserialize<int>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Set<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toSet()
              : null)
          as T;
    }
    if (t == _isc.getType<(String, {Uri? optionalUri})?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<String>(((data as Map)['p'] as List)[0]),
              optionalUri: ((data)['n'] as Map)['optionalUri'] == null
                  ? null
                  : deserialize<Uri>(data['n']['optionalUri']),
            ) as T;
    }
    if (t == List<bool>) {
      return (data as List).map((e) => deserialize<bool>(e)).toList() as T;
    }
    if (t == _isc.getType<List<bool>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<bool>(e)).toList()
              : null)
          as T;
    }
    if (t == List<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toList() as T;
    }
    if (t == _isc.getType<List<double>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<double>(e)).toList()
              : null)
          as T;
    }
    if (t == List<Uri>) {
      return (data as List).map((e) => deserialize<Uri>(e)).toList() as T;
    }
    if (t == _isc.getType<List<Uri>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<Uri>(e)).toList()
              : null)
          as T;
    }
    if (t == List<BigInt>) {
      return (data as List).map((e) => deserialize<BigInt>(e)).toList() as T;
    }
    if (t == _isc.getType<List<BigInt>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<BigInt>(e)).toList()
              : null)
          as T;
    }
    if (t == _isc.getType<List<_ionapfu9.TestEnum>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ionapfu9.TestEnum>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iwxwszsz.Types>) {
      return (data as List).map((e) => deserialize<_iwxwszsz.Types>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_iwxwszsz.Types>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iwxwszsz.Types>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<Map<String, _iwxwszsz.Types>>) {
      return (data as List)
              .map((e) => deserialize<Map<String, _iwxwszsz.Types>>(e))
              .toList()
          as T;
    }
    if (t == Map<String, _iwxwszsz.Types>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<_iwxwszsz.Types>(v)),
      ) as T;
    }
    if (t == _isc.getType<List<Map<String, _iwxwszsz.Types>>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<Map<String, _iwxwszsz.Types>>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<List<_iwxwszsz.Types>>) {
      return (data as List)
              .map((e) => deserialize<List<_iwxwszsz.Types>>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<List<_iwxwszsz.Types>>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<List<_iwxwszsz.Types>>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<(int,)>) {
      return (data as List).map((e) => deserialize<(int,)>(e)).toList() as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<List<(int,)>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)>(e)).toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == List<(int,)?>) {
      return (data as List).map((e) => deserialize<(int,)?>(e)).toList() as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<List<(int,)?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)?>(e)).toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == List<(_ionapfu9.TestEnum,)>) {
      return (data as List)
              .map((e) => deserialize<(_ionapfu9.TestEnum,)>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(_ionapfu9.TestEnum,)>()) {
      return (deserialize<_ionapfu9.TestEnum>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == _isc.getType<List<(_ionapfu9.TestEnum,)>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<(_ionapfu9.TestEnum,)>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(_ionapfu9.TestEnum,)>()) {
      return (deserialize<_ionapfu9.TestEnum>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == Map<int, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) =>
              MapEntry(deserialize<int>(e['k']), deserialize<String>(e['v'])),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<int, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<int>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<bool, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) =>
              MapEntry(deserialize<bool>(e['k']), deserialize<String>(e['v'])),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<bool, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<bool>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<double, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<double>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<double, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<double>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<DateTime, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<DateTime>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<DateTime, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<DateTime>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, String>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<String>(v)),
                )
              : null)
          as T;
    }
    if (t == Map<_idt.ByteData, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<_idt.ByteData>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<_idt.ByteData, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<_idt.ByteData>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<Duration, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<Duration>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<Duration, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<Duration>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<_isc.UuidValue, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<_isc.UuidValue>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<_isc.UuidValue, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<_isc.UuidValue>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<Uri, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) =>
              MapEntry(deserialize<Uri>(e['k']), deserialize<String>(e['v'])),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<Uri, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<Uri>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<BigInt, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<BigInt>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<BigInt, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<BigInt>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<_ionapfu9.TestEnum, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<_ionapfu9.TestEnum>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<_ionapfu9.TestEnum, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<_ionapfu9.TestEnum>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<_i7liykk2.TestEnumStringified, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<_i7liykk2.TestEnumStringified>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<_i7liykk2.TestEnumStringified, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<_i7liykk2.TestEnumStringified>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<_iwxwszsz.Types, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<_iwxwszsz.Types>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<_iwxwszsz.Types, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<_iwxwszsz.Types>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<Map<_iwxwszsz.Types, String>, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<Map<_iwxwszsz.Types, String>>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<Map<_iwxwszsz.Types, String>, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<Map<_iwxwszsz.Types, String>>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<List<_iwxwszsz.Types>, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<List<_iwxwszsz.Types>>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<List<_iwxwszsz.Types>, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<List<_iwxwszsz.Types>>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<(String,), String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<(String,)>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<(String,), String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<(String,)>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == Map<String, bool>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<bool>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, bool>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<bool>(v)),
                )
              : null)
          as T;
    }
    if (t == Map<String, double>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<double>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, double>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<double>(v)),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, DateTime>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<DateTime>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, _idt.ByteData>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_idt.ByteData>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, Duration>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<Duration>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, _isc.UuidValue>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_isc.UuidValue>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, Uri>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<Uri>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, Uri>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<Uri>(v)),
                )
              : null)
          as T;
    }
    if (t == Map<String, BigInt>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<BigInt>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, BigInt>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<BigInt>(v)),
                )
              : null)
          as T;
    }
    if (t == Map<String, _ionapfu9.TestEnum>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_ionapfu9.TestEnum>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<String, _ionapfu9.TestEnum>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_ionapfu9.TestEnum>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, _i7liykk2.TestEnumStringified>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i7liykk2.TestEnumStringified>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<String, _i7liykk2.TestEnumStringified>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_i7liykk2.TestEnumStringified>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, _iwxwszsz.Types>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_iwxwszsz.Types>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, Map<String, _iwxwszsz.Types>>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<Map<String, _iwxwszsz.Types>>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<String, Map<String, _iwxwszsz.Types>>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<Map<String, _iwxwszsz.Types>>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, List<_iwxwszsz.Types>>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<List<_iwxwszsz.Types>>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<String, List<_iwxwszsz.Types>>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<List<_iwxwszsz.Types>>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, (String,)>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<(String,)>(v)),
      ) as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<String, (String,)>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<(String,)>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == Map<String, (String,)?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<(String,)?>(v)),
      ) as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<String, (String,)?>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<(String,)?>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == Map<(String,)?, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<(String,)?>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<(String,)?, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<(String,)?>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(double,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<double>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(DateTime,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<DateTime>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_idt.ByteData,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<_idt.ByteData>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(Duration,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Duration>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_isc.UuidValue,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<_isc.UuidValue>(((data as Map)['p'] as List)[0]),)
                as T;
    }
    if (t == _isc.getType<(Uri,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Uri>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(BigInt,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<BigInt>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_ionapfu9.TestEnum,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<_ionapfu9.TestEnum>(((data as Map)['p'] as List)[0]),)
                as T;
    }
    if (t == _isc.getType<(List<int>,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<List<int>>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(Map<int, int>,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Map<int, int>>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(Set<int>,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Set<int>>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_i0zisc0t.SimpleData,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i0zisc0t.SimpleData>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
    }
    if (t == _isc.getType<({_i0zisc0t.SimpleData namedModel})?>()) {
      return (data == null)
          ? null as T
          : (
              namedModel: deserialize<_i0zisc0t.SimpleData>(
                ((data as Map)['n'] as Map)['namedModel'],
              ),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              (_i0zisc0t.SimpleData, {_i0zisc0t.SimpleData namedModel})?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i0zisc0t.SimpleData>(
                ((data as Map)['p'] as List)[0],
              ),
              namedModel: deserialize<_i0zisc0t.SimpleData>(
                data['n']['namedModel'],
              ),
            ) as T;
    }
    if (t ==
        _isc.getType<((int, String), {(int, String) namedNestedRecord})?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
              namedNestedRecord: deserialize<(int, String)>(
                data['n']['namedNestedRecord'],
              ),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              (
                (List<(_i0zisc0t.SimpleData,)>,), {
                (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
                namedNestedRecord,
              })?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(List<(_i0zisc0t.SimpleData,)>,)>(
                ((data as Map)['p'] as List)[0],
              ),
              namedNestedRecord:
                  deserialize<
                    (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
                  >(data['n']['namedNestedRecord']),
            ) as T;
    }
    if (t == Set<bool>) {
      return (data as List).map((e) => deserialize<bool>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<bool>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<bool>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<double>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<double>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<DateTime>) {
      return (data as List).map((e) => deserialize<DateTime>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<DateTime>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<DateTime>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<_idt.ByteData>) {
      return (data as List).map((e) => deserialize<_idt.ByteData>(e)).toSet()
          as T;
    }
    if (t == _isc.getType<Set<_idt.ByteData>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<_idt.ByteData>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<Duration>) {
      return (data as List).map((e) => deserialize<Duration>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<Duration>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<Duration>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<_isc.UuidValue>) {
      return (data as List).map((e) => deserialize<_isc.UuidValue>(e)).toSet()
          as T;
    }
    if (t == _isc.getType<Set<_isc.UuidValue>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_isc.UuidValue>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == Set<BigInt>) {
      return (data as List).map((e) => deserialize<BigInt>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<BigInt>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<BigInt>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<_ionapfu9.TestEnum>) {
      return (data as List)
              .map((e) => deserialize<_ionapfu9.TestEnum>(e))
              .toSet()
          as T;
    }
    if (t == _isc.getType<Set<_ionapfu9.TestEnum>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ionapfu9.TestEnum>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == Set<_i7liykk2.TestEnumStringified>) {
      return (data as List)
              .map((e) => deserialize<_i7liykk2.TestEnumStringified>(e))
              .toSet()
          as T;
    }
    if (t == _isc.getType<Set<_i7liykk2.TestEnumStringified>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i7liykk2.TestEnumStringified>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == Set<_iwxwszsz.Types>) {
      return (data as List).map((e) => deserialize<_iwxwszsz.Types>(e)).toSet()
          as T;
    }
    if (t == _isc.getType<Set<_iwxwszsz.Types>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iwxwszsz.Types>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == Set<Map<String, _iwxwszsz.Types>>) {
      return (data as List)
              .map((e) => deserialize<Map<String, _iwxwszsz.Types>>(e))
              .toSet()
          as T;
    }
    if (t == _isc.getType<Set<Map<String, _iwxwszsz.Types>>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<Map<String, _iwxwszsz.Types>>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == Set<List<_iwxwszsz.Types>>) {
      return (data as List)
              .map((e) => deserialize<List<_iwxwszsz.Types>>(e))
              .toSet()
          as T;
    }
    if (t == _isc.getType<Set<List<_iwxwszsz.Types>>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<List<_iwxwszsz.Types>>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == Set<(int,)>) {
      return (data as List).map((e) => deserialize<(int,)>(e)).toSet() as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Set<(int,)>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)>(e)).toSet()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == Set<(int,)?>) {
      return (data as List).map((e) => deserialize<(int,)?>(e)).toSet() as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Set<(int,)?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)?>(e)).toSet()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i68e2f8e.SimpleData>) {
      return (data as List)
              .map((e) => deserialize<_i68e2f8e.SimpleData>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<List<int>>) {
      return (data as List).map((e) => deserialize<List<int>>(e)).toList() as T;
    }
    if (t == _isc.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<List<int>?>) {
      return (data as List).map((e) => deserialize<List<int>?>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == _isc.getType<List<List<int>>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<List<int>>(e)).toList()
              : null)
          as T;
    }
    if (t == List<int?>) {
      return (data as List).map((e) => deserialize<int?>(e)).toList() as T;
    }
    if (t == _isc.getType<List<int?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int?>(e)).toList()
              : null)
          as T;
    }
    if (t == List<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toList() as T;
    }
    if (t == List<double?>) {
      return (data as List).map((e) => deserialize<double?>(e)).toList() as T;
    }
    if (t == List<bool>) {
      return (data as List).map((e) => deserialize<bool>(e)).toList() as T;
    }
    if (t == List<bool?>) {
      return (data as List).map((e) => deserialize<bool?>(e)).toList() as T;
    }
    if (t == List<String?>) {
      return (data as List).map((e) => deserialize<String?>(e)).toList() as T;
    }
    if (t == List<DateTime>) {
      return (data as List).map((e) => deserialize<DateTime>(e)).toList() as T;
    }
    if (t == List<DateTime?>) {
      return (data as List).map((e) => deserialize<DateTime?>(e)).toList() as T;
    }
    if (t == List<_idt.ByteData>) {
      return (data as List).map((e) => deserialize<_idt.ByteData>(e)).toList()
          as T;
    }
    if (t == List<_idt.ByteData?>) {
      return (data as List).map((e) => deserialize<_idt.ByteData?>(e)).toList()
          as T;
    }
    if (t == List<_i68e2f8e.SimpleData?>) {
      return (data as List)
              .map((e) => deserialize<_i68e2f8e.SimpleData?>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i68e2f8e.SimpleData>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i68e2f8e.SimpleData>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<List<_i68e2f8e.SimpleData?>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i68e2f8e.SimpleData?>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<Duration>) {
      return (data as List).map((e) => deserialize<Duration>(e)).toList() as T;
    }
    if (t == List<Duration?>) {
      return (data as List).map((e) => deserialize<Duration?>(e)).toList() as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, int>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<int>(v)),
                )
              : null)
          as T;
    }
    if (t == Map<String, Map<String, int>>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<Map<String, int>>(v)),
      ) as T;
    }
    if (t == Map<String, int?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<int?>(v)),
      ) as T;
    }
    if (t == _isc.getType<Map<String, int?>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<int?>(v)),
                )
              : null)
          as T;
    }
    if (t == Map<int, int>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(deserialize<int>(e['k']), deserialize<int>(e['v'])),
        ),
      ) as T;
    }
    if (t == Map<String, Map<int, int>>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<Map<int, int>>(v)),
      ) as T;
    }
    if (t == Map<_ih5exyov.TestEnum, int>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<_ih5exyov.TestEnum>(e['k']),
            deserialize<int>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == Map<String, _ih5exyov.TestEnum>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_ih5exyov.TestEnum>(v),
        ),
      ) as T;
    }
    if (t == Map<String, double>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<double>(v)),
      ) as T;
    }
    if (t == Map<String, double?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<double?>(v)),
      ) as T;
    }
    if (t == Map<String, bool>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<bool>(v)),
      ) as T;
    }
    if (t == Map<String, bool?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<bool?>(v)),
      ) as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
      ) as T;
    }
    if (t == Map<String, String?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<String?>(v)),
      ) as T;
    }
    if (t == Map<String, DateTime>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<DateTime>(v)),
      ) as T;
    }
    if (t == Map<String, DateTime?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<DateTime?>(v)),
      ) as T;
    }
    if (t == Map<String, _idt.ByteData>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<_idt.ByteData>(v)),
      ) as T;
    }
    if (t == Map<String, _idt.ByteData?>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<_idt.ByteData?>(v)),
      ) as T;
    }
    if (t == Map<String, _i68e2f8e.SimpleData>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i68e2f8e.SimpleData>(v),
        ),
      ) as T;
    }
    if (t == Map<int, _i68e2f8e.SimpleData>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<int>(e['k']),
            deserialize<_i68e2f8e.SimpleData>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == Map<int, _i68e2f8e.SimpleData?>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<int>(e['k']),
            deserialize<_i68e2f8e.SimpleData?>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<int, _i68e2f8e.SimpleData?>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<int>(e['k']),
                      deserialize<_i68e2f8e.SimpleData?>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, _i68e2f8e.SimpleData?>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<_i68e2f8e.SimpleData?>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<String, _i68e2f8e.SimpleData>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_i68e2f8e.SimpleData>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, _i68e2f8e.SimpleData?>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<_i68e2f8e.SimpleData?>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == Map<String, Duration>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<Duration>(v)),
      ) as T;
    }
    if (t == Map<String, Duration?>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<Duration?>(v)),
      ) as T;
    }
    if (t == Map<(Map<int, String>, String), String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<(Map<int, String>, String)>(e['k']),
            deserialize<String>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<(Map<int, String>, String)>()) {
      return (
        deserialize<Map<int, String>>(((data as Map)['p'] as List)[0]),
        deserialize<String>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(Map<int, String>, String)>()) {
      return (
        deserialize<Map<int, String>>(((data as Map)['p'] as List)[0]),
        deserialize<String>(data['p'][1]),
      ) as T;
    }
    if (t == Map<int, String>) {
      return Map.fromEntries(
        (data as List).map(
          (e) =>
              MapEntry(deserialize<int>(e['k']), deserialize<String>(e['v'])),
        ),
      ) as T;
    }
    if (t == Map<String, (Map<int, int>,)>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<(Map<int, int>,)>(v)),
      ) as T;
    }
    if (t == _isc.getType<(Map<int, int>,)>()) {
      return (deserialize<Map<int, int>>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == _isc.getType<(Map<int, int>,)>()) {
      return (deserialize<Map<int, int>>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == Map<DateTime, bool>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<DateTime>(e['k']),
            deserialize<bool>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<Map<DateTime, bool>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<DateTime>(e['k']),
                      deserialize<bool>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<int, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<int>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == List<_i312scxx.UserInfo>) {
      return (data as List)
              .map((e) => deserialize<_i312scxx.UserInfo>(e))
              .toList()
          as T;
    }
    if (t == Set<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toSet() as T;
    }
    if (t == Set<_i68e2f8e.SimpleData>) {
      return (data as List)
              .map((e) => deserialize<_i68e2f8e.SimpleData>(e))
              .toSet()
          as T;
    }
    if (t == List<Set<_i68e2f8e.SimpleData>>) {
      return (data as List)
              .map((e) => deserialize<Set<_i68e2f8e.SimpleData>>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(int, BigInt)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<BigInt>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(String, _itefpq8v.PolymorphicParent)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<_itefpq8v.PolymorphicParent>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int?,)>()) {
      return (
        ((data as Map)['p'] as List)[0] == null
            ? null
            : deserialize<int>(data['p'][0]),
      ) as T;
    }
    if (t == _isc.getType<(int?,)?>()) {
      return (data == null)
          ? null as T
          : (
              ((data as Map)['p'] as List)[0] == null
                  ? null
                  : deserialize<int>(data['p'][0]),
            ) as T;
    }
    if (t == _isc.getType<(int, String)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<String>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int, String)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<int>(((data as Map)['p'] as List)[0]),
              deserialize<String>(data['p'][1]),
            ) as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<int>(((data as Map)['p'] as List)[0]),
              deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
            ) as T;
    }
    if (t == _isc.getType<(List<_i68e2f8e.SimpleData>, int)>()) {
      return (
        deserialize<List<_i68e2f8e.SimpleData>>(
          ((data as Map)['p'] as List)[0],
        ),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(Map<String, int>,)>()) {
      return (deserialize<Map<String, int>>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == _isc.getType<(Set<(int,)>,)>()) {
      return (deserialize<Set<(int,)>>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == Set<(int,)>) {
      return (data as List).map((e) => deserialize<(int,)>(e)).toSet() as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<({int number, String text})>()) {
      return (
        number: deserialize<int>(((data as Map)['n'] as Map)['number']),
        text: deserialize<String>(data['n']['text']),
      ) as T;
    }
    if (t == _isc.getType<({int number, String text})?>()) {
      return (data == null)
          ? null as T
          : (
              number: deserialize<int>(((data as Map)['n'] as Map)['number']),
              text: deserialize<String>(data['n']['text']),
            ) as T;
    }
    if (t == _isc.getType<({_i68e2f8e.SimpleData data, int number})>()) {
      return (
        data: deserialize<_i68e2f8e.SimpleData>(
          ((data as Map)['n'] as Map)['data'],
        ),
        number: deserialize<int>(data['n']['number']),
      ) as T;
    }
    if (t == _isc.getType<({_i68e2f8e.SimpleData data, int number})?>()) {
      return (data == null)
          ? null as T
          : (
              data: deserialize<_i68e2f8e.SimpleData>(
                ((data as Map)['n'] as Map)['data'],
              ),
              number: deserialize<int>(data['n']['number']),
            ) as T;
    }
    if (t == _isc.getType<({_i68e2f8e.SimpleData? data, int? number})>()) {
      return (
        data: ((data as Map)['n'] as Map)['data'] == null
            ? null
            : deserialize<_i68e2f8e.SimpleData>(data['n']['data']),
        number: ((data)['n'] as Map)['number'] == null
            ? null
            : deserialize<int>(data['n']['number']),
      ) as T;
    }
    if (t == _isc.getType<({int count, List<_i68e2f8e.SimpleData>? rows})?>()) {
      return (data == null)
          ? null as T
          : (
              count: deserialize<int>(((data as Map)['n'] as Map)['count']),
              rows: ((data)['n'] as Map)['rows'] == null
                  ? null
                  : deserialize<List<_i68e2f8e.SimpleData>>(data['n']['rows']),
            ) as T;
    }
    if (t == _isc.getType<({Map<int, int> intIntMap})>()) {
      return (
        intIntMap: deserialize<Map<int, int>>(
          ((data as Map)['n'] as Map)['intIntMap'],
        ),
      ) as T;
    }
    if (t == _isc.getType<({Set<(bool,)> boolSet})>()) {
      return (
        boolSet: deserialize<Set<(bool,)>>(
          ((data as Map)['n'] as Map)['boolSet'],
        ),
      ) as T;
    }
    if (t == Set<(bool,)>) {
      return (data as List).map((e) => deserialize<(bool,)>(e)).toSet() as T;
    }
    if (t == _isc.getType<(bool,)>()) {
      return (deserialize<bool>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(bool,)>()) {
      return (deserialize<bool>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(Map<(Map<int, String>, String), String>,)>()) {
      return (
        deserialize<Map<(Map<int, String>, String), String>>(
          ((data as Map)['p'] as List)[0],
        ),
      ) as T;
    }
    if (t == _isc.getType<(int, {_i68e2f8e.SimpleData data})>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        data: deserialize<_i68e2f8e.SimpleData>(data['n']['data']),
      ) as T;
    }
    if (t == _isc.getType<(int, {_i68e2f8e.SimpleData data})?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<int>(((data as Map)['p'] as List)[0]),
              data: deserialize<_i68e2f8e.SimpleData>(data['n']['data']),
            ) as T;
    }
    if (t == List<(int, _i68e2f8e.SimpleData)>) {
      return (data as List)
              .map((e) => deserialize<(int, _i68e2f8e.SimpleData)>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
      ) as T;
    }
    if (t == List<(int, _i68e2f8e.SimpleData)?>) {
      return (data as List)
              .map((e) => deserialize<(int, _i68e2f8e.SimpleData)?>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<int>(((data as Map)['p'] as List)[0]),
              deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
            ) as T;
    }
    if (t == List<(List<_i68e2f8e.SimpleData>, int)?>) {
      return (data as List)
              .map((e) => deserialize<(List<_i68e2f8e.SimpleData>, int)?>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(List<_i68e2f8e.SimpleData>, int)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<List<_i68e2f8e.SimpleData>>(
                ((data as Map)['p'] as List)[0],
              ),
              deserialize<int>(data['p'][1]),
            ) as T;
    }
    if (t == _isc.getType<List<(List<_i68e2f8e.SimpleData>, int)?>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<(List<_i68e2f8e.SimpleData>, int)?>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(List<_i68e2f8e.SimpleData>, int)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<List<_i68e2f8e.SimpleData>>(
                ((data as Map)['p'] as List)[0],
              ),
              deserialize<int>(data['p'][1]),
            ) as T;
    }
    if (t == _isc.getType<(List<_i68e2f8e.SimpleData>, int)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<List<_i68e2f8e.SimpleData>>(
                ((data as Map)['p'] as List)[0],
              ),
              deserialize<int>(data['p'][1]),
            ) as T;
    }
    if (t == Set<(int, _i68e2f8e.SimpleData)>) {
      return (data as List)
              .map((e) => deserialize<(int, _i68e2f8e.SimpleData)>(e))
              .toSet()
          as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
      ) as T;
    }
    if (t == Set<(int, _i68e2f8e.SimpleData)?>) {
      return (data as List)
              .map((e) => deserialize<(int, _i68e2f8e.SimpleData)?>(e))
              .toSet()
          as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<int>(((data as Map)['p'] as List)[0]),
              deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
            ) as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<Set<(int, _i68e2f8e.SimpleData)>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<(int, _i68e2f8e.SimpleData)>(e))
                    .toSet()
              : null)
          as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
      ) as T;
    }
    if (t == Map<String, (int, _i68e2f8e.SimpleData)>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<(int, _i68e2f8e.SimpleData)>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
      ) as T;
    }
    if (t == Map<String, (int, _i68e2f8e.SimpleData)?>) {
      return (data as Map).map(
        (k, v) => MapEntry(
          deserialize<String>(k),
          deserialize<(int, _i68e2f8e.SimpleData)?>(v),
        ),
      ) as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<int>(((data as Map)['p'] as List)[0]),
              deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
            ) as T;
    }
    if (t == Map<(String, int), (int, _i68e2f8e.SimpleData)>) {
      return Map.fromEntries(
        (data as List).map(
          (e) => MapEntry(
            deserialize<(String, int)>(e['k']),
            deserialize<(int, _i68e2f8e.SimpleData)>(e['v']),
          ),
        ),
      ) as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int, _i68e2f8e.SimpleData)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<_i68e2f8e.SimpleData>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t == Map<String, List<Set<(int,)>>>) {
      return (data as Map).map(
        (k, v) =>
            MapEntry(deserialize<String>(k), deserialize<List<Set<(int,)>>>(v)),
      ) as T;
    }
    if (t == List<Set<(int,)>>) {
      return (data as List).map((e) => deserialize<Set<(int,)>>(e)).toList()
          as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == Set<List<Map<String, (int,)>>>) {
      return (data as List)
              .map((e) => deserialize<List<Map<String, (int,)>>>(e))
              .toSet()
          as T;
    }
    if (t == List<Map<String, (int,)>>) {
      return (data as List)
              .map((e) => deserialize<Map<String, (int,)>>(e))
              .toList()
          as T;
    }
    if (t == Map<String, (int,)>) {
      return (data as Map).map(
        (k, v) => MapEntry(deserialize<String>(k), deserialize<(int,)>(v)),
      ) as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t ==
        _isc.getType<({(_i68e2f8e.SimpleData, double) namedSubRecord})>()) {
      return (
        namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
          ((data as Map)['n'] as Map)['namedSubRecord'],
        ),
      ) as T;
    }
    if (t == _isc.getType<(_i68e2f8e.SimpleData, double)>()) {
      return (
        deserialize<_i68e2f8e.SimpleData>(((data as Map)['p'] as List)[0]),
        deserialize<double>(data['p'][1]),
      ) as T;
    }
    if (t ==
        _isc.getType<({(_i68e2f8e.SimpleData, double)? namedSubRecord})>()) {
      return (
        namedSubRecord: ((data as Map)['n'] as Map)['namedSubRecord'] == null
            ? null
            : deserialize<(_i68e2f8e.SimpleData, double)>(
                data['n']['namedSubRecord'],
              ),
      ) as T;
    }
    if (t == _isc.getType<(_i68e2f8e.SimpleData, double)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i68e2f8e.SimpleData>(
                ((data as Map)['p'] as List)[0],
              ),
              deserialize<double>(data['p'][1]),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})
            >()) {
      return (
        deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
        namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
          data['n']['namedSubRecord'],
        ),
      ) as T;
    }
    if (t ==
        List<
          ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})
        >) {
      return (data as List)
              .map(
                (e) =>
                    deserialize<
                      (
                        (int, String), {
                        (_i68e2f8e.SimpleData, double) namedSubRecord,
                      })
                    >(e),
              )
              .toList()
          as T;
    }
    if (t ==
        _isc
            .getType<
              ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})
            >()) {
      return (
        deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
        namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
          data['n']['namedSubRecord'],
        ),
      ) as T;
    }
    if (t ==
        List<
          ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
        >) {
      return (data as List)
              .map(
                (e) =>
                    deserialize<
                      (
                        (int, String), {
                        (_i68e2f8e.SimpleData, double) namedSubRecord,
                      })?
                    >(e),
              )
              .toList()
          as T;
    }
    if (t ==
        _isc
            .getType<
              ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
              namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
                data['n']['namedSubRecord'],
              ),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              List<
                (
                  (int, String), {
                  (_i68e2f8e.SimpleData, double) namedSubRecord,
                })?
              >?
            >()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) =>
                          deserialize<
                            (
                              (int, String), {
                              (_i68e2f8e.SimpleData, double) namedSubRecord,
                            })?
                          >(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t ==
        _isc
            .getType<
              ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
              namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
                data['n']['namedSubRecord'],
              ),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
              namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
                data['n']['namedSubRecord'],
              ),
            ) as T;
    }
    if (t == _isc.getType<(int?, _i89s5423.ProjectStreamingClass?)>()) {
      return (
        ((data as Map)['p'] as List)[0] == null
            ? null
            : deserialize<int>(data['p'][0]),
        ((data)['p'] as List)[1] == null
            ? null
            : deserialize<_i89s5423.ProjectStreamingClass>(data['p'][1]),
      ) as T;
    }
    if (t == Set<Set<int>>) {
      return (data as List).map((e) => deserialize<Set<int>>(e)).toSet() as T;
    }
    if (t == Set<List<int>>) {
      return (data as List).map((e) => deserialize<List<int>>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<Set<int>?>) {
      return (data as List).map((e) => deserialize<Set<int>?>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toSet()
              : null)
          as T;
    }
    if (t == _isc.getType<Set<Set<int>>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<Set<int>>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<int?>) {
      return (data as List).map((e) => deserialize<int?>(e)).toSet() as T;
    }
    if (t == _isc.getType<Set<int?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int?>(e)).toSet()
              : null)
          as T;
    }
    if (t == Set<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toSet() as T;
    }
    if (t == Set<double?>) {
      return (data as List).map((e) => deserialize<double?>(e)).toSet() as T;
    }
    if (t == Set<bool>) {
      return (data as List).map((e) => deserialize<bool>(e)).toSet() as T;
    }
    if (t == Set<bool?>) {
      return (data as List).map((e) => deserialize<bool?>(e)).toSet() as T;
    }
    if (t == Set<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toSet() as T;
    }
    if (t == Set<String?>) {
      return (data as List).map((e) => deserialize<String?>(e)).toSet() as T;
    }
    if (t == Set<DateTime>) {
      return (data as List).map((e) => deserialize<DateTime>(e)).toSet() as T;
    }
    if (t == Set<DateTime?>) {
      return (data as List).map((e) => deserialize<DateTime?>(e)).toSet() as T;
    }
    if (t == Set<_idt.ByteData>) {
      return (data as List).map((e) => deserialize<_idt.ByteData>(e)).toSet()
          as T;
    }
    if (t == Set<_idt.ByteData?>) {
      return (data as List).map((e) => deserialize<_idt.ByteData?>(e)).toSet()
          as T;
    }
    if (t == Set<_i68e2f8e.SimpleData?>) {
      return (data as List)
              .map((e) => deserialize<_i68e2f8e.SimpleData?>(e))
              .toSet()
          as T;
    }
    if (t == Set<Duration>) {
      return (data as List).map((e) => deserialize<Duration>(e)).toSet() as T;
    }
    if (t == Set<Duration?>) {
      return (data as List).map((e) => deserialize<Duration?>(e)).toSet() as T;
    }
    if (t == List<_izst1ldh.Types>) {
      return (data as List).map((e) => deserialize<_izst1ldh.Types>(e)).toList()
          as T;
    }
    if (t == _isc.getType<(String, (int, bool))>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<(int, bool)>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int, bool)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<bool>(data['p'][1]),
      ) as T;
    }
    if (t == List<(String, (int, bool))>) {
      return (data as List)
              .map((e) => deserialize<(String, (int, bool))>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(String, (int, bool))>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<(int, bool)>(data['p'][1]),
      ) as T;
    }
    if (t ==
        _isc
            .getType<
              (
                String,
                (
                  Map<String, int>, {
                  bool flag,
                  _i68e2f8e.SimpleData simpleData,
                }),
              )
            >()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData})
        >(data['p'][1]),
      ) as T;
    }
    if (t ==
        _isc
            .getType<
              (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData})
            >()) {
      return (
        deserialize<Map<String, int>>(((data as Map)['p'] as List)[0]),
        flag: deserialize<bool>(data['n']['flag']),
        simpleData: deserialize<_i68e2f8e.SimpleData>(data['n']['simpleData']),
      ) as T;
    }
    if (t == List<(String, int)>) {
      return (data as List).map((e) => deserialize<(String, int)>(e)).toList()
          as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t ==
        _isc
            .getType<
              (
                String,
                (
                  Map<String, int>, {
                  bool flag,
                  _i68e2f8e.SimpleData simpleData,
                }),
              )?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<String>(((data as Map)['p'] as List)[0]),
              deserialize<
                (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData})
              >(data['p'][1]),
            ) as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<List<(String, int)>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<(String, int)>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int, String)>()) {
      return (
        deserialize<int>(((data as Map)['p'] as List)[0]),
        deserialize<String>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(_i89s5423.ModuleClass,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i89s5423.ModuleClass>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
    }
    if (t == _isc.getType<(bool,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<bool>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_i7liykk2.TestEnumStringified,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i7liykk2.TestEnumStringified>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
    }
    if (t == _isc.getType<(_i7liykk2.TestEnumStringified,)>()) {
      return (
        deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['p'] as List)[0],
        ),
      ) as T;
    }
    if (t == _isc.getType<List<(_i7liykk2.TestEnumStringified,)>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<(_i7liykk2.TestEnumStringified,)>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(_i7liykk2.TestEnumStringified,)>()) {
      return (
        deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['p'] as List)[0],
        ),
      ) as T;
    }
    if (t == _isc.getType<(_i7liykk2.TestEnumStringified,)>()) {
      return (
        deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['p'] as List)[0],
        ),
      ) as T;
    }
    if (t == _isc.getType<(_il5sr7xc.Nullability,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_il5sr7xc.Nullability>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
    }
    if (t == _isc.getType<({_i7liykk2.TestEnumStringified value})?>()) {
      return (data == null)
          ? null as T
          : (
              value: deserialize<_i7liykk2.TestEnumStringified>(
                ((data as Map)['n'] as Map)['value'],
              ),
            ) as T;
    }
    if (t == _isc.getType<({_i7liykk2.TestEnumStringified value})>()) {
      return (
        value: deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['n'] as Map)['value'],
        ),
      ) as T;
    }
    if (t == _isc.getType<List<({_i7liykk2.TestEnumStringified value})>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) =>
                          deserialize<({_i7liykk2.TestEnumStringified value})>(
                            e,
                          ),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<({_i7liykk2.TestEnumStringified value})>()) {
      return (
        value: deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['n'] as Map)['value'],
        ),
      ) as T;
    }
    if (t == _isc.getType<({_i7liykk2.TestEnumStringified value})>()) {
      return (
        value: deserialize<_i7liykk2.TestEnumStringified>(
          ((data as Map)['n'] as Map)['value'],
        ),
      ) as T;
    }
    if (t == _isc.getType<({_i89s5423.ModuleClass value})?>()) {
      return (data == null)
          ? null as T
          : (
              value: deserialize<_i89s5423.ModuleClass>(
                ((data as Map)['n'] as Map)['value'],
              ),
            ) as T;
    }
    if (t == _isc.getType<({_il5sr7xc.Nullability value})?>()) {
      return (data == null)
          ? null as T
          : (
              value: deserialize<_il5sr7xc.Nullability>(
                ((data as Map)['n'] as Map)['value'],
              ),
            ) as T;
    }
    if (t == _isc.getType<(String, {Uri? optionalUri})?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<String>(((data as Map)['p'] as List)[0]),
              optionalUri: ((data)['n'] as Map)['optionalUri'] == null
                  ? null
                  : deserialize<Uri>(data['n']['optionalUri']),
            ) as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<List<(int,)>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)>(e)).toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<List<(int,)?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)?>(e)).toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_ionapfu9.TestEnum,)>()) {
      return (deserialize<_ionapfu9.TestEnum>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == _isc.getType<List<(_ionapfu9.TestEnum,)>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<(_ionapfu9.TestEnum,)>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(_ionapfu9.TestEnum,)>()) {
      return (deserialize<_ionapfu9.TestEnum>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == _isc.getType<(_ionapfu9.TestEnum,)>()) {
      return (deserialize<_ionapfu9.TestEnum>(((data as Map)['p'] as List)[0]),)
          as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<(String,), String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<(String,)>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<String, (String,)>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<(String,)>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)>()) {
      return (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<String, (String,)?>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) => MapEntry(
                    deserialize<String>(k),
                    deserialize<(String,)?>(v),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Map<(String,)?, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<(String,)?>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<(String,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<String>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(double,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<double>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(DateTime,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<DateTime>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_idt.ByteData,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<_idt.ByteData>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(Duration,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Duration>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_isc.UuidValue,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<_isc.UuidValue>(((data as Map)['p'] as List)[0]),)
                as T;
    }
    if (t == _isc.getType<(Uri,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Uri>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(BigInt,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<BigInt>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_ionapfu9.TestEnum,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<_ionapfu9.TestEnum>(((data as Map)['p'] as List)[0]),)
                as T;
    }
    if (t == _isc.getType<(List<int>,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<List<int>>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(Map<int, int>,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Map<int, int>>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(Set<int>,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<Set<int>>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(_i0zisc0t.SimpleData,)?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i0zisc0t.SimpleData>(
                ((data as Map)['p'] as List)[0],
              ),
            ) as T;
    }
    if (t == _isc.getType<({_i0zisc0t.SimpleData namedModel})?>()) {
      return (data == null)
          ? null as T
          : (
              namedModel: deserialize<_i0zisc0t.SimpleData>(
                ((data as Map)['n'] as Map)['namedModel'],
              ),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              (_i0zisc0t.SimpleData, {_i0zisc0t.SimpleData namedModel})?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<_i0zisc0t.SimpleData>(
                ((data as Map)['p'] as List)[0],
              ),
              namedModel: deserialize<_i0zisc0t.SimpleData>(
                data['n']['namedModel'],
              ),
            ) as T;
    }
    if (t ==
        _isc.getType<((int, String), {(int, String) namedNestedRecord})?>()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
              namedNestedRecord: deserialize<(int, String)>(
                data['n']['namedNestedRecord'],
              ),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              (
                (List<(_i0zisc0t.SimpleData,)>,), {
                (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
                namedNestedRecord,
              })?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(List<(_i0zisc0t.SimpleData,)>,)>(
                ((data as Map)['p'] as List)[0],
              ),
              namedNestedRecord:
                  deserialize<
                    (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
                  >(data['n']['namedNestedRecord']),
            ) as T;
    }
    if (t == _isc.getType<(List<(_i0zisc0t.SimpleData,)>,)>()) {
      return (
        deserialize<List<(_i0zisc0t.SimpleData,)>>(
          ((data as Map)['p'] as List)[0],
        ),
      ) as T;
    }
    if (t == List<(_i0zisc0t.SimpleData,)>) {
      return (data as List)
              .map((e) => deserialize<(_i0zisc0t.SimpleData,)>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(_i0zisc0t.SimpleData,)>()) {
      return (
        deserialize<_i0zisc0t.SimpleData>(((data as Map)['p'] as List)[0]),
      ) as T;
    }
    if (t == _isc.getType<(_i0zisc0t.SimpleData,)>()) {
      return (
        deserialize<_i0zisc0t.SimpleData>(((data as Map)['p'] as List)[0]),
      ) as T;
    }
    if (t ==
        _isc
            .getType<
              (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
            >()) {
      return (
        deserialize<_i0zisc0t.SimpleData>(((data as Map)['p'] as List)[0]),
        deserialize<Map<String, _i0zisc0t.SimpleData>>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Set<(int,)>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)>(e)).toSet()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)>()) {
      return (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _isc.getType<Set<(int,)?>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<(int,)?>(e)).toSet()
              : null)
          as T;
    }
    if (t == _isc.getType<(int,)?>()) {
      return (data == null)
          ? null as T
          : (deserialize<int>(((data as Map)['p'] as List)[0]),) as T;
    }
    if (t == _ilwf0zl1.CustomClass) {
      return _ilwf0zl1.CustomClass.fromJson(data) as T;
    }
    if (t == _ilwf0zl1.CustomClass2) {
      return _ilwf0zl1.CustomClass2.fromJson(data) as T;
    }
    if (t == _ilwf0zl1.ProtocolCustomClass) {
      return _ilwf0zl1.ProtocolCustomClass.fromJson(data) as T;
    }
    if (t == _ilwf0zl1.ExternalCustomClass) {
      return _ilwf0zl1.ExternalCustomClass.fromJson(data) as T;
    }
    if (t == _ilwf0zl1.FreezedCustomClass) {
      return _ilwf0zl1.FreezedCustomClass.fromJson(data) as T;
    }
    if (t == _isc.getType<_ilwf0zl1.CustomClass?>()) {
      return (data != null ? _ilwf0zl1.CustomClass.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilwf0zl1.CustomClass2?>()) {
      return (data != null ? _ilwf0zl1.CustomClass2.fromJson(data) : null) as T;
    }
    if (t ==
        _isc.getType<_ilwf0zl1.CustomClassWithoutProtocolSerialization?>()) {
      return (data != null
              ? _ilwf0zl1.CustomClassWithoutProtocolSerialization.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerialization?>()) {
      return (data != null
              ? _ilwf0zl1.CustomClassWithProtocolSerialization.fromJson(data)
              : null)
          as T;
    }
    if (t ==
        _isc.getType<_ilwf0zl1.CustomClassWithProtocolSerializationMethod?>()) {
      return (data != null
              ? _ilwf0zl1.CustomClassWithProtocolSerializationMethod.fromJson(
                  data,
                )
              : null)
          as T;
    }
    if (t == _isc.getType<_ilwf0zl1.ProtocolCustomClass?>()) {
      return (data != null
              ? _ilwf0zl1.ProtocolCustomClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ilwf0zl1.ExternalCustomClass?>()) {
      return (data != null
              ? _ilwf0zl1.ExternalCustomClass.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ilwf0zl1.FreezedCustomClass?>()) {
      return (data != null ? _ilwf0zl1.FreezedCustomClass.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<List<_i68e2f8e.SimpleData>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i68e2f8e.SimpleData>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(String, _itefpq8v.PolymorphicParent)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<_itefpq8v.PolymorphicParent>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(int?,)?>()) {
      return (data == null)
          ? null as T
          : (
              ((data as Map)['p'] as List)[0] == null
                  ? null
                  : deserialize<int>(data['p'][0]),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
              namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
                data['n']['namedSubRecord'],
              ),
            ) as T;
    }
    if (t ==
        _isc
            .getType<
              List<
                (
                  (int, String), {
                  (_i68e2f8e.SimpleData, double) namedSubRecord,
                })?
              >?
            >()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) =>
                          deserialize<
                            (
                              (int, String), {
                              (_i68e2f8e.SimpleData, double) namedSubRecord,
                            })?
                          >(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t ==
        _isc
            .getType<
              ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<(int, String)>(((data as Map)['p'] as List)[0]),
              namedSubRecord: deserialize<(_i68e2f8e.SimpleData, double)>(
                data['n']['namedSubRecord'],
              ),
            ) as T;
    }
    if (t == _isc.getType<(int?, _i89s5423.ProjectStreamingClass?)>()) {
      return (
        ((data as Map)['p'] as List)[0] == null
            ? null
            : deserialize<int>(data['p'][0]),
        ((data)['p'] as List)[1] == null
            ? null
            : deserialize<_i89s5423.ProjectStreamingClass>(data['p'][1]),
      ) as T;
    }
    if (t ==
        _isc
            .getType<
              (
                String,
                (
                  Map<String, int>, {
                  bool flag,
                  _i68e2f8e.SimpleData simpleData,
                }),
              )
            >()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData})
        >(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t ==
        _isc
            .getType<
              (
                String,
                (
                  Map<String, int>, {
                  bool flag,
                  _i68e2f8e.SimpleData simpleData,
                }),
              )?
            >()) {
      return (data == null)
          ? null as T
          : (
              deserialize<String>(((data as Map)['p'] as List)[0]),
              deserialize<
                (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData})
              >(data['p'][1]),
            ) as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
    }
    if (t == _isc.getType<List<(String, int)>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<(String, int)>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<(String, int)>()) {
      return (
        deserialize<String>(((data as Map)['p'] as List)[0]),
        deserialize<int>(data['p'][1]),
      ) as T;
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
      _ilwf0zl1.CustomClass => 'CustomClass',
      _ilwf0zl1.CustomClass2 => 'CustomClass2',
      _ilwf0zl1.CustomClassWithoutProtocolSerialization =>
        'CustomClassWithoutProtocolSerialization',
      _ilwf0zl1.CustomClassWithProtocolSerialization =>
        'CustomClassWithProtocolSerialization',
      _ilwf0zl1.CustomClassWithProtocolSerializationMethod =>
        'CustomClassWithProtocolSerializationMethod',
      _ilwf0zl1.ProtocolCustomClass => 'ProtocolCustomClass',
      _ilwf0zl1.ExternalCustomClass => 'ExternalCustomClass',
      _ilwf0zl1.FreezedCustomClass => 'FreezedCustomClass',
      _ihs9bjzx.ByIndexEnumWithNameValue => 'ByIndexEnumWithNameValue',
      _iwdug2n0.ByNameEnumWithNameValue => 'ByNameEnumWithNameValue',
      _ik6ri27s.CourseUuid => 'CourseUuid',
      _icdgc05t.EnrollmentInt => 'EnrollmentInt',
      _ibrjea6w.StudentUuid => 'StudentUuid',
      _isj7c5mo.ArenaUuid => 'ArenaUuid',
      _ivdpnfmj.PlayerUuid => 'PlayerUuid',
      _ivehlt2f.TeamInt => 'TeamInt',
      _i3jtpxta.CommentInt => 'CommentInt',
      _iimgofmw.CustomerInt => 'CustomerInt',
      _iywnby31.OrderUuid => 'OrderUuid',
      _ifwqt4rb.AddressUuid => 'AddressUuid',
      _idhvg1zk.CitizenInt => 'CitizenInt',
      _i5vwm04a.CompanyUuid => 'CompanyUuid',
      _iu7osokh.TownInt => 'TownInt',
      _ixc9sah8.ChangedIdTypeSelf => 'ChangedIdTypeSelf',
      _i0xynk61.CustomIdRelated => 'CustomIdRelated',
      _ifrvxa90.DateTimeIdDefaultModel => 'DateTimeIdDefaultModel',
      _ihp4odw2.DateTimeIdDefaultPersist => 'DateTimeIdDefaultPersist',
      _iczrutgt.DateTimeIdModel => 'DateTimeIdModel',
      _ipaqbs0q.DurationIdModel => 'DurationIdModel',
      _irx335o3.IntIdModel => 'IntIdModel',
      _izy2ul2j.StringIdModel => 'StringIdModel',
      _i9zz7sfv.StringIdBase => 'StringIdBase',
      _iqx2n66g.UuidIdModel => 'UuidIdModel',
      _icrmubzc.BigIntDefault => 'BigIntDefault',
      _i1xsun18.BigIntDefaultMix => 'BigIntDefaultMix',
      _i332rqur.BigIntDefaultModel => 'BigIntDefaultModel',
      _ia4nw21o.BigIntDefaultPersist => 'BigIntDefaultPersist',
      _ilirabmz.BoolDefault => 'BoolDefault',
      _iwhzartq.BoolDefaultMix => 'BoolDefaultMix',
      _izvr7tnf.BoolDefaultModel => 'BoolDefaultModel',
      _i135uugo.BoolDefaultPersist => 'BoolDefaultPersist',
      _iro0mlkq.DateTimeDefault => 'DateTimeDefault',
      _igjm2894.DateTimeDefaultMix => 'DateTimeDefaultMix',
      _ivkcoq83.DateTimeDefaultModel => 'DateTimeDefaultModel',
      _iaqar0o9.DateTimeDefaultPersist => 'DateTimeDefaultPersist',
      _izu05ym4.DoubleDefault => 'DoubleDefault',
      _iou6kksr.DoubleDefaultMix => 'DoubleDefaultMix',
      _i9xv7g6i.DoubleDefaultModel => 'DoubleDefaultModel',
      _iynhhcdw.DoubleDefaultPersist => 'DoubleDefaultPersist',
      _ixvw8l6s.DurationDefault => 'DurationDefault',
      _ialx1ytx.DurationDefaultMix => 'DurationDefaultMix',
      _i5aouk9m.DurationDefaultModel => 'DurationDefaultModel',
      _ij5e1q2b.DurationDefaultPersist => 'DurationDefaultPersist',
      _ihqxpva2.EnumDefault => 'EnumDefault',
      _iyezrrxn.EnumDefaultMix => 'EnumDefaultMix',
      _iw4wb1ju.EnumDefaultModel => 'EnumDefaultModel',
      _i0p9yn0v.EnumDefaultPersist => 'EnumDefaultPersist',
      _i4ekvn16.ByIndexEnum => 'ByIndexEnum',
      _ihrgmscf.ByNameEnum => 'ByNameEnum',
      _iirkfcfb.DefaultValueEnum => 'DefaultValueEnum',
      _iv40kyzq.DefaultException => 'DefaultException',
      _i8t3u1nx.IntDefault => 'IntDefault',
      _iummzlp0.IntDefaultMix => 'IntDefaultMix',
      _i4rypx08.IntDefaultModel => 'IntDefaultModel',
      _imhmhhwa.IntDefaultPersist => 'IntDefaultPersist',
      _i4d8z6ds.StringDefault => 'StringDefault',
      _iu6k5fkj.StringDefaultMix => 'StringDefaultMix',
      _ihmqo6od.StringDefaultModel => 'StringDefaultModel',
      _ih6giyf6.StringDefaultPersist => 'StringDefaultPersist',
      _i2y701qf.UriDefault => 'UriDefault',
      _iib8h1yl.UriDefaultMix => 'UriDefaultMix',
      _i1to0y5o.UriDefaultModel => 'UriDefaultModel',
      _isi15w9f.UriDefaultPersist => 'UriDefaultPersist',
      _ihsadwhl.UuidDefault => 'UuidDefault',
      _ignwr848.UuidDefaultMix => 'UuidDefaultMix',
      _i15gwzho.UuidDefaultModel => 'UuidDefaultModel',
      _i2v866bf.UuidDefaultPersist => 'UuidDefaultPersist',
      _io8dlrxh.DeferrableRelationInitiallyDeferred =>
        'DeferrableRelationInitiallyDeferred',
      _inmfeda2.DeferrableRelationInitiallyImmediate =>
        'DeferrableRelationInitiallyImmediate',
      _izxfibiy.DeferrableRelationParent => 'DeferrableRelationParent',
      _i9l9xrkt.EmptyModel => 'EmptyModel',
      _ikufh0vd.EmptyModelRelationItem => 'EmptyModelRelationItem',
      _iw4y4x6s.EmptyModelWithTable => 'EmptyModelWithTable',
      _iy7bezig.RelationEmptyModel => 'RelationEmptyModel',
      _i1vx2qjs.ExceptionDetail => 'ExceptionDetail',
      _is77lrdb.ExceptionWithData => 'ExceptionWithData',
      _ihvnwbvd.ExceptionWithModelList => 'ExceptionWithModelList',
      _ikh95zxc.ChildClassExplicitColumn => 'ChildClassExplicitColumn',
      _i1y2idkw.NonTableParentClass => 'NonTableParentClass',
      _i7hqkfn7.ModifiedColumnName => 'ModifiedColumnName',
      _ix2lcsu0.Department => 'Department',
      _ixlcmx78.Employee => 'Employee',
      _iw4adtsk.Contractor => 'Contractor',
      _i83a3u3u.Service => 'Service',
      _iox92era.TableWithExplicitColumnName => 'TableWithExplicitColumnName',
      _isas41s9.ImmutableChildObject => 'ImmutableChildObject',
      _i8ali8rk.ImmutableChildObjectWithNoAdditionalFields =>
        'ImmutableChildObjectWithNoAdditionalFields',
      _ib4436rb.ImmutableObject => 'ImmutableObject',
      _i5o8gk0d.ImmutableObjectWithImmutableObject =>
        'ImmutableObjectWithImmutableObject',
      _ifcovr71.ImmutableObjectWithList => 'ImmutableObjectWithList',
      _i7chvx7t.ImmutableObjectWithMap => 'ImmutableObjectWithMap',
      _ijpel12b.ImmutableObjectWithMultipleFields =>
        'ImmutableObjectWithMultipleFields',
      _im6ib46o.ImmutableObjectWithNoFields => 'ImmutableObjectWithNoFields',
      _iz0jdatm.ImmutableObjectWithRecord => 'ImmutableObjectWithRecord',
      _ij73d01s.ImmutableObjectWithTable => 'ImmutableObjectWithTable',
      _i6bj8wy3.ImmutableObjectWithTwentyFields =>
        'ImmutableObjectWithTwentyFields',
      _ix35kamj.ChildClass => 'ChildClass',
      _ibdvdtnv.ChildWithDefault => 'ChildWithDefault',
      _i57yjwwl.ChildClassWithoutId => 'ChildClassWithoutId',
      _i4ydso50.ExtendedAppException => 'ExtendedAppException',
      _iw7pve41.BaseAppException => 'BaseAppException',
      _iaxkp5y4.NotFoundException => 'NotFoundException',
      _iaxkp5y4.ValidationException => 'ValidationException',
      _io7upog0.ParentClass => 'ParentClass',
      _i5sz4l10.GrandparentClass => 'GrandparentClass',
      _ijexcijb.ParentClassWithoutId => 'ParentClassWithoutId',
      _iolet7jc.GrandparentClassWithId => 'GrandparentClassWithId',
      _i2aipqpt.ChildEntity => 'ChildEntity',
      _i9odpwsh.BaseEntity => 'BaseEntity',
      _ir6jlp3k.ParentEntity => 'ParentEntity',
      _igefthms.NonServerOnlyParentClass => 'NonServerOnlyParentClass',
      _iitvxe69.ParentWithDefault => 'ParentWithDefault',
      _ipndfib1.PolymorphicGrandChild => 'PolymorphicGrandChild',
      _i11uofdz.PolymorphicChild => 'PolymorphicChild',
      _iqb6eppn.PolymorphicChildContainer => 'PolymorphicChildContainer',
      _iw07om20.ModulePolymorphicChildContainer =>
        'ModulePolymorphicChildContainer',
      _icfkf6u0.SimilarButNotParent => 'SimilarButNotParent',
      _i5oq3fsk.PolymorphicParent => 'PolymorphicParent',
      _ih2dgm3r.UnrelatedToPolymorphism => 'UnrelatedToPolymorphism',
      _ij7m744x.SealedGrandChild => 'SealedGrandChild',
      _ij7m744x.SealedChild => 'SealedChild',
      _iwv9x21d.SealedChildOnlyRequired => 'SealedChildOnlyRequired',
      _iot07lpq.SealedListChild => 'SealedListChild',
      _i620t4p6.SealedListItem => 'SealedListItem',
      _ij7m744x.SealedOtherChild => 'SealedOtherChild',
      _iycanyn2.CityWithLongTableName => 'CityWithLongTableName',
      _ifbzwpkm.OrganizationWithLongTableName =>
        'OrganizationWithLongTableName',
      _iy2gklrg.PersonWithLongTableName => 'PersonWithLongTableName',
      _i37b4f1x.MaxFieldName => 'MaxFieldName',
      _ilm8ux21.LongImplicitIdField => 'LongImplicitIdField',
      _i5zyye9l.LongImplicitIdFieldCollection =>
        'LongImplicitIdFieldCollection',
      _irdava0x.RelationToMultipleMaxFieldName =>
        'RelationToMultipleMaxFieldName',
      _i14q426c.UserNote => 'UserNote',
      _i0cmztzz.UserNoteCollection => 'UserNoteCollection',
      _ivgcl1bh.UserNoteCollectionWithALongName =>
        'UserNoteCollectionWithALongName',
      _i7zqea9a.UserNoteWithALongName => 'UserNoteWithALongName',
      _ify1vf7h.MultipleMaxFieldName => 'MultipleMaxFieldName',
      _i0i33txy.City => 'City',
      _iffzpgud.Organization => 'Organization',
      _i9x7ls0c.Person => 'Person',
      _iepu1h7u.BleedChild => 'BleedChild',
      _ipkncx5k.BleedRoot => 'BleedRoot',
      _icno6wzp.FkRelationCompany => 'FkRelationCompany',
      _is64bt6d.FkRelationEmployee => 'FkRelationEmployee',
      _iu6o6gsh.FkRelationOffice => 'FkRelationOffice',
      _ilvqc6dx.GeneratedRelationCompany => 'GeneratedRelationCompany',
      _i3ralext.GeneratedRelationEmployee => 'GeneratedRelationEmployee',
      _isfv2yco.GeneratedRelationOffice => 'GeneratedRelationOffice',
      _iy2buo88.Course => 'Course',
      _i8v11x6h.Enrollment => 'Enrollment',
      _ig5mtn0e.Student => 'Student',
      _ian3gu05.ObjectUser => 'ObjectUser',
      _i1h6ufx7.ParentUser => 'ParentUser',
      _ikwieien.Arena => 'Arena',
      _ip8wmh4s.Player => 'Player',
      _ifa5hwxy.Team => 'Team',
      _ii7cxuye.Comment => 'Comment',
      _i1nwi4iv.Customer => 'Customer',
      _if51mnnb.Book => 'Book',
      _itdsc4u0.Chapter => 'Chapter',
      _is5jy3ez.Order => 'Order',
      _i6uupgbr.Address => 'Address',
      _igeuyxnu.Citizen => 'Citizen',
      _if6srpch.Company => 'Company',
      _igjnmbwc.Town => 'Town',
      _ic5jbe8i.Blocking => 'Blocking',
      _ijj92mp1.Member => 'Member',
      _ib9keugy.Cat => 'Cat',
      _iyh1zt5l.Post => 'Post',
      _ikm3lhvl.ModuleDatatype => 'ModuleDatatype',
      _i6x889hl.MyFeatureModel => 'MyFeatureModel',
      _i47v6vne.MyTriggerType => 'MyTriggerType',
      _il5sr7xc.Nullability => 'Nullability',
      _iz2gvrid.NullsDistinctData => 'NullsDistinctData',
      _i9ffbppf.ObjectFieldPersist => 'ObjectFieldPersist',
      _iahgl0he.ObjectFieldScopes => 'ObjectFieldScopes',
      _ioxr67zo.ObjectWithBit => 'ObjectWithBit',
      _iz58zhle.ObjectWithByteData => 'ObjectWithByteData',
      _i6zp404a.ObjectWithCustomClass => 'ObjectWithCustomClass',
      _ijtijns8.ObjectWithDuration => 'ObjectWithDuration',
      _i9hzn3wb.ObjectWithDynamic => 'ObjectWithDynamic',
      _ip2vqluy.ObjectWithEnum => 'ObjectWithEnum',
      _iwdrmoge.ObjectWithEnumEnhanced => 'ObjectWithEnumEnhanced',
      _io7bb4tk.ObjectWithGeographyGeometryCollection =>
        'ObjectWithGeographyGeometryCollection',
      _icdfatkc.ObjectWithGeographyLineString =>
        'ObjectWithGeographyLineString',
      _i2wdw9b4.ObjectWithGeographyPoint => 'ObjectWithGeographyPoint',
      _ignhorhm.ObjectWithGeographyPolygon => 'ObjectWithGeographyPolygon',
      _iy6ksgxz.ObjectWithHalfVector => 'ObjectWithHalfVector',
      _inemzov5.ObjectWithIndex => 'ObjectWithIndex',
      _ihyvenpw.ObjectWithJsonb => 'ObjectWithJsonb',
      _i4p0t2g0.ObjectWithJsonbClassLevel => 'ObjectWithJsonbClassLevel',
      _i26q9u41.ObjectWithMaps => 'ObjectWithMaps',
      _i2qtgitl.ObjectWithNullableCustomClass =>
        'ObjectWithNullableCustomClass',
      _i4hr2e9p.ObjectWithObject => 'ObjectWithObject',
      _io0t3u2c.ObjectWithParent => 'ObjectWithParent',
      _im4j7lpz.ObjectWithSealedClass => 'ObjectWithSealedClass',
      _itdevv9e.ObjectWithSealedException => 'ObjectWithSealedException',
      _ihluvkmz.ObjectWithSelfParent => 'ObjectWithSelfParent',
      _i8t20dyr.ObjectWithSparseVector => 'ObjectWithSparseVector',
      _imx80w87.ObjectWithTrgm => 'ObjectWithTrgm',
      _iusk9w05.ObjectWithUuid => 'ObjectWithUuid',
      _itmc4j9i.ObjectWithVector => 'ObjectWithVector',
      _ificmsie.Record => 'Record',
      _i2aw39a6.RelatedUniqueData => 'RelatedUniqueData',
      _iiggggl6.ExceptionWithRequiredField => 'ExceptionWithRequiredField',
      _iv7egjxb.ModelWithRequiredField => 'ModelWithRequiredField',
      _ixhyrkj6.ScopeNoneFields => 'ScopeNoneFields',
      _igfnl8bc.ScopeServerOnlyFieldChild => 'ScopeServerOnlyFieldChild',
      _it7f5mv0.ScopeServerOnlyField => 'ScopeServerOnlyField',
      _i8lxkh3j.DefaultServerOnlyClass => 'DefaultServerOnlyClass',
      _i96dkulb.DefaultServerOnlyEnum => 'DefaultServerOnlyEnum',
      _ilb1g1z5.NotServerOnlyClass => 'NotServerOnlyClass',
      _ik117x9c.NotServerOnlyEnum => 'NotServerOnlyEnum',
      _izzkyevr.ServerOnlyClassField => 'ServerOnlyClassField',
      _iy81tiee.ServerOnlyDefault => 'ServerOnlyDefault',
      _iz7kinop.SessionAuthInfo => 'SessionAuthInfo',
      _icmi6q0i.SharedModelContainer => 'SharedModelContainer',
      _iu5vt3uc.SharedModelSubclass => 'SharedModelSubclass',
      _i0zisc0t.SimpleData => 'SimpleData',
      _iyexv7xa.SimpleDataList => 'SimpleDataList',
      _iu6b143l.SimpleDataMap => 'SimpleDataMap',
      _ikkvbzqw.SimpleDataObject => 'SimpleDataObject',
      _i1duz4kf.SimpleDateTime => 'SimpleDateTime',
      _il2trryf.ModelInSubfolder => 'ModelInSubfolder',
      _ionapfu9.TestEnum => 'TestEnum',
      _icplrpi3.TestEnumDefaultSerialization => 'TestEnumDefaultSerialization',
      _it39smib.TestEnumEnhanced => 'TestEnumEnhanced',
      _izw460bh.TestEnumEnhancedByName => 'TestEnumEnhancedByName',
      _i7liykk2.TestEnumStringified => 'TestEnumStringified',
      _iwxwszsz.Types => 'Types',
      _irfb5ten.TypesList => 'TypesList',
      _i81vljk7.TypesMap => 'TypesMap',
      _irmygd7t.TypesRecord => 'TypesRecord',
      _iiutqksg.TypesSet => 'TypesSet',
      _ir494j8f.TypesSetRequired => 'TypesSetRequired',
      _iufhyrjh.UniqueData => 'UniqueData',
      _ip8yzqii.UniqueDataWithNonPersist => 'UniqueDataWithNonPersist',
      _iwbeyn4p.UpsertTestModel => 'UpsertTestModel',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'serverpod_test.',
        '',
      );
    }

    switch (data) {
      case _ilwf0zl1.CustomClass():
        return 'CustomClass';
      case _ilwf0zl1.CustomClass2():
        return 'CustomClass2';
      case _ilwf0zl1.CustomClassWithoutProtocolSerialization():
        return 'CustomClassWithoutProtocolSerialization';
      case _ilwf0zl1.CustomClassWithProtocolSerialization():
        return 'CustomClassWithProtocolSerialization';
      case _ilwf0zl1.CustomClassWithProtocolSerializationMethod():
        return 'CustomClassWithProtocolSerializationMethod';
      case _ilwf0zl1.ProtocolCustomClass():
        return 'ProtocolCustomClass';
      case _ilwf0zl1.ExternalCustomClass():
        return 'ExternalCustomClass';
      case _ilwf0zl1.FreezedCustomClass():
        return 'FreezedCustomClass';
      case _ihs9bjzx.ByIndexEnumWithNameValue():
        return 'ByIndexEnumWithNameValue';
      case _iwdug2n0.ByNameEnumWithNameValue():
        return 'ByNameEnumWithNameValue';
      case _ik6ri27s.CourseUuid():
        return 'CourseUuid';
      case _icdgc05t.EnrollmentInt():
        return 'EnrollmentInt';
      case _ibrjea6w.StudentUuid():
        return 'StudentUuid';
      case _isj7c5mo.ArenaUuid():
        return 'ArenaUuid';
      case _ivdpnfmj.PlayerUuid():
        return 'PlayerUuid';
      case _ivehlt2f.TeamInt():
        return 'TeamInt';
      case _i3jtpxta.CommentInt():
        return 'CommentInt';
      case _iimgofmw.CustomerInt():
        return 'CustomerInt';
      case _iywnby31.OrderUuid():
        return 'OrderUuid';
      case _ifwqt4rb.AddressUuid():
        return 'AddressUuid';
      case _idhvg1zk.CitizenInt():
        return 'CitizenInt';
      case _i5vwm04a.CompanyUuid():
        return 'CompanyUuid';
      case _iu7osokh.TownInt():
        return 'TownInt';
      case _ixc9sah8.ChangedIdTypeSelf():
        return 'ChangedIdTypeSelf';
      case _i0xynk61.CustomIdRelated():
        return 'CustomIdRelated';
      case _ifrvxa90.DateTimeIdDefaultModel():
        return 'DateTimeIdDefaultModel';
      case _ihp4odw2.DateTimeIdDefaultPersist():
        return 'DateTimeIdDefaultPersist';
      case _iczrutgt.DateTimeIdModel():
        return 'DateTimeIdModel';
      case _ipaqbs0q.DurationIdModel():
        return 'DurationIdModel';
      case _irx335o3.IntIdModel():
        return 'IntIdModel';
      case _izy2ul2j.StringIdModel():
        return 'StringIdModel';
      case _i9zz7sfv.StringIdBase():
        return 'StringIdBase';
      case _iqx2n66g.UuidIdModel():
        return 'UuidIdModel';
      case _icrmubzc.BigIntDefault():
        return 'BigIntDefault';
      case _i1xsun18.BigIntDefaultMix():
        return 'BigIntDefaultMix';
      case _i332rqur.BigIntDefaultModel():
        return 'BigIntDefaultModel';
      case _ia4nw21o.BigIntDefaultPersist():
        return 'BigIntDefaultPersist';
      case _ilirabmz.BoolDefault():
        return 'BoolDefault';
      case _iwhzartq.BoolDefaultMix():
        return 'BoolDefaultMix';
      case _izvr7tnf.BoolDefaultModel():
        return 'BoolDefaultModel';
      case _i135uugo.BoolDefaultPersist():
        return 'BoolDefaultPersist';
      case _iro0mlkq.DateTimeDefault():
        return 'DateTimeDefault';
      case _igjm2894.DateTimeDefaultMix():
        return 'DateTimeDefaultMix';
      case _ivkcoq83.DateTimeDefaultModel():
        return 'DateTimeDefaultModel';
      case _iaqar0o9.DateTimeDefaultPersist():
        return 'DateTimeDefaultPersist';
      case _izu05ym4.DoubleDefault():
        return 'DoubleDefault';
      case _iou6kksr.DoubleDefaultMix():
        return 'DoubleDefaultMix';
      case _i9xv7g6i.DoubleDefaultModel():
        return 'DoubleDefaultModel';
      case _iynhhcdw.DoubleDefaultPersist():
        return 'DoubleDefaultPersist';
      case _ixvw8l6s.DurationDefault():
        return 'DurationDefault';
      case _ialx1ytx.DurationDefaultMix():
        return 'DurationDefaultMix';
      case _i5aouk9m.DurationDefaultModel():
        return 'DurationDefaultModel';
      case _ij5e1q2b.DurationDefaultPersist():
        return 'DurationDefaultPersist';
      case _ihqxpva2.EnumDefault():
        return 'EnumDefault';
      case _iyezrrxn.EnumDefaultMix():
        return 'EnumDefaultMix';
      case _iw4wb1ju.EnumDefaultModel():
        return 'EnumDefaultModel';
      case _i0p9yn0v.EnumDefaultPersist():
        return 'EnumDefaultPersist';
      case _i4ekvn16.ByIndexEnum():
        return 'ByIndexEnum';
      case _ihrgmscf.ByNameEnum():
        return 'ByNameEnum';
      case _iirkfcfb.DefaultValueEnum():
        return 'DefaultValueEnum';
      case _iv40kyzq.DefaultException():
        return 'DefaultException';
      case _i8t3u1nx.IntDefault():
        return 'IntDefault';
      case _iummzlp0.IntDefaultMix():
        return 'IntDefaultMix';
      case _i4rypx08.IntDefaultModel():
        return 'IntDefaultModel';
      case _imhmhhwa.IntDefaultPersist():
        return 'IntDefaultPersist';
      case _i4d8z6ds.StringDefault():
        return 'StringDefault';
      case _iu6k5fkj.StringDefaultMix():
        return 'StringDefaultMix';
      case _ihmqo6od.StringDefaultModel():
        return 'StringDefaultModel';
      case _ih6giyf6.StringDefaultPersist():
        return 'StringDefaultPersist';
      case _i2y701qf.UriDefault():
        return 'UriDefault';
      case _iib8h1yl.UriDefaultMix():
        return 'UriDefaultMix';
      case _i1to0y5o.UriDefaultModel():
        return 'UriDefaultModel';
      case _isi15w9f.UriDefaultPersist():
        return 'UriDefaultPersist';
      case _ihsadwhl.UuidDefault():
        return 'UuidDefault';
      case _ignwr848.UuidDefaultMix():
        return 'UuidDefaultMix';
      case _i15gwzho.UuidDefaultModel():
        return 'UuidDefaultModel';
      case _i2v866bf.UuidDefaultPersist():
        return 'UuidDefaultPersist';
      case _io8dlrxh.DeferrableRelationInitiallyDeferred():
        return 'DeferrableRelationInitiallyDeferred';
      case _inmfeda2.DeferrableRelationInitiallyImmediate():
        return 'DeferrableRelationInitiallyImmediate';
      case _izxfibiy.DeferrableRelationParent():
        return 'DeferrableRelationParent';
      case _i9l9xrkt.EmptyModel():
        return 'EmptyModel';
      case _ikufh0vd.EmptyModelRelationItem():
        return 'EmptyModelRelationItem';
      case _iw4y4x6s.EmptyModelWithTable():
        return 'EmptyModelWithTable';
      case _iy7bezig.RelationEmptyModel():
        return 'RelationEmptyModel';
      case _i1vx2qjs.ExceptionDetail():
        return 'ExceptionDetail';
      case _is77lrdb.ExceptionWithData():
        return 'ExceptionWithData';
      case _ihvnwbvd.ExceptionWithModelList():
        return 'ExceptionWithModelList';
      case _ikh95zxc.ChildClassExplicitColumn():
        return 'ChildClassExplicitColumn';
      case _i1y2idkw.NonTableParentClass():
        return 'NonTableParentClass';
      case _i7hqkfn7.ModifiedColumnName():
        return 'ModifiedColumnName';
      case _ix2lcsu0.Department():
        return 'Department';
      case _ixlcmx78.Employee():
        return 'Employee';
      case _iw4adtsk.Contractor():
        return 'Contractor';
      case _i83a3u3u.Service():
        return 'Service';
      case _iox92era.TableWithExplicitColumnName():
        return 'TableWithExplicitColumnName';
      case _isas41s9.ImmutableChildObject():
        return 'ImmutableChildObject';
      case _i8ali8rk.ImmutableChildObjectWithNoAdditionalFields():
        return 'ImmutableChildObjectWithNoAdditionalFields';
      case _ib4436rb.ImmutableObject():
        return 'ImmutableObject';
      case _i5o8gk0d.ImmutableObjectWithImmutableObject():
        return 'ImmutableObjectWithImmutableObject';
      case _ifcovr71.ImmutableObjectWithList():
        return 'ImmutableObjectWithList';
      case _i7chvx7t.ImmutableObjectWithMap():
        return 'ImmutableObjectWithMap';
      case _ijpel12b.ImmutableObjectWithMultipleFields():
        return 'ImmutableObjectWithMultipleFields';
      case _im6ib46o.ImmutableObjectWithNoFields():
        return 'ImmutableObjectWithNoFields';
      case _iz0jdatm.ImmutableObjectWithRecord():
        return 'ImmutableObjectWithRecord';
      case _ij73d01s.ImmutableObjectWithTable():
        return 'ImmutableObjectWithTable';
      case _i6bj8wy3.ImmutableObjectWithTwentyFields():
        return 'ImmutableObjectWithTwentyFields';
      case _ix35kamj.ChildClass():
        return 'ChildClass';
      case _ibdvdtnv.ChildWithDefault():
        return 'ChildWithDefault';
      case _i57yjwwl.ChildClassWithoutId():
        return 'ChildClassWithoutId';
      case _i4ydso50.ExtendedAppException():
        return 'ExtendedAppException';
      case _iw7pve41.BaseAppException():
        return 'BaseAppException';
      case _iaxkp5y4.NotFoundException():
        return 'NotFoundException';
      case _iaxkp5y4.ValidationException():
        return 'ValidationException';
      case _io7upog0.ParentClass():
        return 'ParentClass';
      case _i5sz4l10.GrandparentClass():
        return 'GrandparentClass';
      case _ijexcijb.ParentClassWithoutId():
        return 'ParentClassWithoutId';
      case _iolet7jc.GrandparentClassWithId():
        return 'GrandparentClassWithId';
      case _i2aipqpt.ChildEntity():
        return 'ChildEntity';
      case _i9odpwsh.BaseEntity():
        return 'BaseEntity';
      case _ir6jlp3k.ParentEntity():
        return 'ParentEntity';
      case _igefthms.NonServerOnlyParentClass():
        return 'NonServerOnlyParentClass';
      case _iitvxe69.ParentWithDefault():
        return 'ParentWithDefault';
      case _ipndfib1.PolymorphicGrandChild():
        return 'PolymorphicGrandChild';
      case _i11uofdz.PolymorphicChild():
        return 'PolymorphicChild';
      case _iqb6eppn.PolymorphicChildContainer():
        return 'PolymorphicChildContainer';
      case _iw07om20.ModulePolymorphicChildContainer():
        return 'ModulePolymorphicChildContainer';
      case _icfkf6u0.SimilarButNotParent():
        return 'SimilarButNotParent';
      case _i5oq3fsk.PolymorphicParent():
        return 'PolymorphicParent';
      case _ih2dgm3r.UnrelatedToPolymorphism():
        return 'UnrelatedToPolymorphism';
      case _ij7m744x.SealedGrandChild():
        return 'SealedGrandChild';
      case _ij7m744x.SealedChild():
        return 'SealedChild';
      case _iwv9x21d.SealedChildOnlyRequired():
        return 'SealedChildOnlyRequired';
      case _iot07lpq.SealedListChild():
        return 'SealedListChild';
      case _i620t4p6.SealedListItem():
        return 'SealedListItem';
      case _ij7m744x.SealedOtherChild():
        return 'SealedOtherChild';
      case _iycanyn2.CityWithLongTableName():
        return 'CityWithLongTableName';
      case _ifbzwpkm.OrganizationWithLongTableName():
        return 'OrganizationWithLongTableName';
      case _iy2gklrg.PersonWithLongTableName():
        return 'PersonWithLongTableName';
      case _i37b4f1x.MaxFieldName():
        return 'MaxFieldName';
      case _ilm8ux21.LongImplicitIdField():
        return 'LongImplicitIdField';
      case _i5zyye9l.LongImplicitIdFieldCollection():
        return 'LongImplicitIdFieldCollection';
      case _irdava0x.RelationToMultipleMaxFieldName():
        return 'RelationToMultipleMaxFieldName';
      case _i14q426c.UserNote():
        return 'UserNote';
      case _i0cmztzz.UserNoteCollection():
        return 'UserNoteCollection';
      case _ivgcl1bh.UserNoteCollectionWithALongName():
        return 'UserNoteCollectionWithALongName';
      case _i7zqea9a.UserNoteWithALongName():
        return 'UserNoteWithALongName';
      case _ify1vf7h.MultipleMaxFieldName():
        return 'MultipleMaxFieldName';
      case _i0i33txy.City():
        return 'City';
      case _iffzpgud.Organization():
        return 'Organization';
      case _i9x7ls0c.Person():
        return 'Person';
      case _iepu1h7u.BleedChild():
        return 'BleedChild';
      case _ipkncx5k.BleedRoot():
        return 'BleedRoot';
      case _icno6wzp.FkRelationCompany():
        return 'FkRelationCompany';
      case _is64bt6d.FkRelationEmployee():
        return 'FkRelationEmployee';
      case _iu6o6gsh.FkRelationOffice():
        return 'FkRelationOffice';
      case _ilvqc6dx.GeneratedRelationCompany():
        return 'GeneratedRelationCompany';
      case _i3ralext.GeneratedRelationEmployee():
        return 'GeneratedRelationEmployee';
      case _isfv2yco.GeneratedRelationOffice():
        return 'GeneratedRelationOffice';
      case _iy2buo88.Course():
        return 'Course';
      case _i8v11x6h.Enrollment():
        return 'Enrollment';
      case _ig5mtn0e.Student():
        return 'Student';
      case _ian3gu05.ObjectUser():
        return 'ObjectUser';
      case _i1h6ufx7.ParentUser():
        return 'ParentUser';
      case _ikwieien.Arena():
        return 'Arena';
      case _ip8wmh4s.Player():
        return 'Player';
      case _ifa5hwxy.Team():
        return 'Team';
      case _ii7cxuye.Comment():
        return 'Comment';
      case _i1nwi4iv.Customer():
        return 'Customer';
      case _if51mnnb.Book():
        return 'Book';
      case _itdsc4u0.Chapter():
        return 'Chapter';
      case _is5jy3ez.Order():
        return 'Order';
      case _i6uupgbr.Address():
        return 'Address';
      case _igeuyxnu.Citizen():
        return 'Citizen';
      case _if6srpch.Company():
        return 'Company';
      case _igjnmbwc.Town():
        return 'Town';
      case _ic5jbe8i.Blocking():
        return 'Blocking';
      case _ijj92mp1.Member():
        return 'Member';
      case _ib9keugy.Cat():
        return 'Cat';
      case _iyh1zt5l.Post():
        return 'Post';
      case _ikm3lhvl.ModuleDatatype():
        return 'ModuleDatatype';
      case _i6x889hl.MyFeatureModel():
        return 'MyFeatureModel';
      case _i47v6vne.MyTriggerType():
        return 'MyTriggerType';
      case _il5sr7xc.Nullability():
        return 'Nullability';
      case _iz2gvrid.NullsDistinctData():
        return 'NullsDistinctData';
      case _i9ffbppf.ObjectFieldPersist():
        return 'ObjectFieldPersist';
      case _iahgl0he.ObjectFieldScopes():
        return 'ObjectFieldScopes';
      case _ioxr67zo.ObjectWithBit():
        return 'ObjectWithBit';
      case _iz58zhle.ObjectWithByteData():
        return 'ObjectWithByteData';
      case _i6zp404a.ObjectWithCustomClass():
        return 'ObjectWithCustomClass';
      case _ijtijns8.ObjectWithDuration():
        return 'ObjectWithDuration';
      case _i9hzn3wb.ObjectWithDynamic():
        return 'ObjectWithDynamic';
      case _ip2vqluy.ObjectWithEnum():
        return 'ObjectWithEnum';
      case _iwdrmoge.ObjectWithEnumEnhanced():
        return 'ObjectWithEnumEnhanced';
      case _io7bb4tk.ObjectWithGeographyGeometryCollection():
        return 'ObjectWithGeographyGeometryCollection';
      case _icdfatkc.ObjectWithGeographyLineString():
        return 'ObjectWithGeographyLineString';
      case _i2wdw9b4.ObjectWithGeographyPoint():
        return 'ObjectWithGeographyPoint';
      case _ignhorhm.ObjectWithGeographyPolygon():
        return 'ObjectWithGeographyPolygon';
      case _iy6ksgxz.ObjectWithHalfVector():
        return 'ObjectWithHalfVector';
      case _inemzov5.ObjectWithIndex():
        return 'ObjectWithIndex';
      case _ihyvenpw.ObjectWithJsonb():
        return 'ObjectWithJsonb';
      case _i4p0t2g0.ObjectWithJsonbClassLevel():
        return 'ObjectWithJsonbClassLevel';
      case _i26q9u41.ObjectWithMaps():
        return 'ObjectWithMaps';
      case _i2qtgitl.ObjectWithNullableCustomClass():
        return 'ObjectWithNullableCustomClass';
      case _i4hr2e9p.ObjectWithObject():
        return 'ObjectWithObject';
      case _io0t3u2c.ObjectWithParent():
        return 'ObjectWithParent';
      case _im4j7lpz.ObjectWithSealedClass():
        return 'ObjectWithSealedClass';
      case _itdevv9e.ObjectWithSealedException():
        return 'ObjectWithSealedException';
      case _ihluvkmz.ObjectWithSelfParent():
        return 'ObjectWithSelfParent';
      case _i8t20dyr.ObjectWithSparseVector():
        return 'ObjectWithSparseVector';
      case _imx80w87.ObjectWithTrgm():
        return 'ObjectWithTrgm';
      case _iusk9w05.ObjectWithUuid():
        return 'ObjectWithUuid';
      case _itmc4j9i.ObjectWithVector():
        return 'ObjectWithVector';
      case _ificmsie.Record():
        return 'Record';
      case _i2aw39a6.RelatedUniqueData():
        return 'RelatedUniqueData';
      case _iiggggl6.ExceptionWithRequiredField():
        return 'ExceptionWithRequiredField';
      case _iv7egjxb.ModelWithRequiredField():
        return 'ModelWithRequiredField';
      case _ixhyrkj6.ScopeNoneFields():
        return 'ScopeNoneFields';
      case _igfnl8bc.ScopeServerOnlyFieldChild():
        return 'ScopeServerOnlyFieldChild';
      case _it7f5mv0.ScopeServerOnlyField():
        return 'ScopeServerOnlyField';
      case _i8lxkh3j.DefaultServerOnlyClass():
        return 'DefaultServerOnlyClass';
      case _i96dkulb.DefaultServerOnlyEnum():
        return 'DefaultServerOnlyEnum';
      case _ilb1g1z5.NotServerOnlyClass():
        return 'NotServerOnlyClass';
      case _ik117x9c.NotServerOnlyEnum():
        return 'NotServerOnlyEnum';
      case _izzkyevr.ServerOnlyClassField():
        return 'ServerOnlyClassField';
      case _iy81tiee.ServerOnlyDefault():
        return 'ServerOnlyDefault';
      case _iz7kinop.SessionAuthInfo():
        return 'SessionAuthInfo';
      case _icmi6q0i.SharedModelContainer():
        return 'SharedModelContainer';
      case _iu5vt3uc.SharedModelSubclass():
        return 'SharedModelSubclass';
      case _i0zisc0t.SimpleData():
        return 'SimpleData';
      case _iyexv7xa.SimpleDataList():
        return 'SimpleDataList';
      case _iu6b143l.SimpleDataMap():
        return 'SimpleDataMap';
      case _ikkvbzqw.SimpleDataObject():
        return 'SimpleDataObject';
      case _i1duz4kf.SimpleDateTime():
        return 'SimpleDateTime';
      case _il2trryf.ModelInSubfolder():
        return 'ModelInSubfolder';
      case _ionapfu9.TestEnum():
        return 'TestEnum';
      case _icplrpi3.TestEnumDefaultSerialization():
        return 'TestEnumDefaultSerialization';
      case _it39smib.TestEnumEnhanced():
        return 'TestEnumEnhanced';
      case _izw460bh.TestEnumEnhancedByName():
        return 'TestEnumEnhancedByName';
      case _i7liykk2.TestEnumStringified():
        return 'TestEnumStringified';
      case _iwxwszsz.Types():
        return 'Types';
      case _irfb5ten.TypesList():
        return 'TypesList';
      case _i81vljk7.TypesMap():
        return 'TypesMap';
      case _irmygd7t.TypesRecord():
        return 'TypesRecord';
      case _iiutqksg.TypesSet():
        return 'TypesSet';
      case _ir494j8f.TypesSetRequired():
        return 'TypesSetRequired';
      case _iufhyrjh.UniqueData():
        return 'UniqueData';
      case _ip8yzqii.UniqueDataWithNonPersist():
        return 'UniqueDataWithNonPersist';
      case _iwbeyn4p.UpsertTestModel():
        return 'UpsertTestModel';
    }
    if (data is List<int>) {
      return 'List<int>';
    }
    if (data is List<_i68e2f8e.SimpleData>) {
      return 'List<SimpleData>';
    }
    if (data is List<_i312scxx.UserInfo>) {
      return 'List<serverpod_auth.UserInfo>';
    }
    if (data is List<_i68e2f8e.SimpleData>?) {
      return 'List<SimpleData>?';
    }
    if (data is List<_i68e2f8e.SimpleData?>) {
      return 'List<SimpleData?>';
    }
    if (data is Set<int>) {
      return 'Set<int>';
    }
    if (data is Set<_i68e2f8e.SimpleData>) {
      return 'Set<SimpleData>';
    }
    if (data is List<Set<_i68e2f8e.SimpleData>>) {
      return 'List<Set<SimpleData>>';
    }
    if (data is (String, _itefpq8v.PolymorphicParent)) {
      return '(String,PolymorphicParent)';
    }
    if (data is (int?,)?) {
      return '(int?,)?';
    }
    if (data
        is List<
          ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?
        >?) {
      return 'List<((int,String),{(SimpleData,double) namedSubRecord})?>?';
    }
    if (data is (int?, _i89s5423.ProjectStreamingClass?)) {
      return '(int?,serverpod_test_module.ProjectStreamingClass?)';
    }
    if (data
        is (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )) {
      return '(String,(Map<String,int>,{bool flag,SimpleData simpleData}))';
    }
    if (data is List<(String, int)>) {
      return 'List<(String,int)>';
    }
    if (data
        is (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )?) {
      return '(String,(Map<String,int>,{bool flag,SimpleData simpleData}))?';
    }
    if (data is List<(String, int)>?) {
      return 'List<(String,int)>?';
    }
    className = _i312scxx.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod_auth.$className';
    }
    className = _i89s5423.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_test_module.$className';
    }
    className = _iyerxm0e.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_test_shared_module.$className';
    }
    className = _ilwf0zl1.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_test_shared.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'CustomClass') {
      return deserialize<_ilwf0zl1.CustomClass>(data['data']);
    }
    if (dataClassName == 'CustomClass2') {
      return deserialize<_ilwf0zl1.CustomClass2>(data['data']);
    }
    if (dataClassName == 'CustomClassWithoutProtocolSerialization') {
      return deserialize<_ilwf0zl1.CustomClassWithoutProtocolSerialization>(
        data['data'],
      );
    }
    if (dataClassName == 'CustomClassWithProtocolSerialization') {
      return deserialize<_ilwf0zl1.CustomClassWithProtocolSerialization>(
        data['data'],
      );
    }
    if (dataClassName == 'CustomClassWithProtocolSerializationMethod') {
      return deserialize<_ilwf0zl1.CustomClassWithProtocolSerializationMethod>(
        data['data'],
      );
    }
    if (dataClassName == 'ProtocolCustomClass') {
      return deserialize<_ilwf0zl1.ProtocolCustomClass>(data['data']);
    }
    if (dataClassName == 'ExternalCustomClass') {
      return deserialize<_ilwf0zl1.ExternalCustomClass>(data['data']);
    }
    if (dataClassName == 'FreezedCustomClass') {
      return deserialize<_ilwf0zl1.FreezedCustomClass>(data['data']);
    }
    if (dataClassName == 'ByIndexEnumWithNameValue') {
      return deserialize<_ihs9bjzx.ByIndexEnumWithNameValue>(data['data']);
    }
    if (dataClassName == 'ByNameEnumWithNameValue') {
      return deserialize<_iwdug2n0.ByNameEnumWithNameValue>(data['data']);
    }
    if (dataClassName == 'CourseUuid') {
      return deserialize<_ik6ri27s.CourseUuid>(data['data']);
    }
    if (dataClassName == 'EnrollmentInt') {
      return deserialize<_icdgc05t.EnrollmentInt>(data['data']);
    }
    if (dataClassName == 'StudentUuid') {
      return deserialize<_ibrjea6w.StudentUuid>(data['data']);
    }
    if (dataClassName == 'ArenaUuid') {
      return deserialize<_isj7c5mo.ArenaUuid>(data['data']);
    }
    if (dataClassName == 'PlayerUuid') {
      return deserialize<_ivdpnfmj.PlayerUuid>(data['data']);
    }
    if (dataClassName == 'TeamInt') {
      return deserialize<_ivehlt2f.TeamInt>(data['data']);
    }
    if (dataClassName == 'CommentInt') {
      return deserialize<_i3jtpxta.CommentInt>(data['data']);
    }
    if (dataClassName == 'CustomerInt') {
      return deserialize<_iimgofmw.CustomerInt>(data['data']);
    }
    if (dataClassName == 'OrderUuid') {
      return deserialize<_iywnby31.OrderUuid>(data['data']);
    }
    if (dataClassName == 'AddressUuid') {
      return deserialize<_ifwqt4rb.AddressUuid>(data['data']);
    }
    if (dataClassName == 'CitizenInt') {
      return deserialize<_idhvg1zk.CitizenInt>(data['data']);
    }
    if (dataClassName == 'CompanyUuid') {
      return deserialize<_i5vwm04a.CompanyUuid>(data['data']);
    }
    if (dataClassName == 'TownInt') {
      return deserialize<_iu7osokh.TownInt>(data['data']);
    }
    if (dataClassName == 'ChangedIdTypeSelf') {
      return deserialize<_ixc9sah8.ChangedIdTypeSelf>(data['data']);
    }
    if (dataClassName == 'CustomIdRelated') {
      return deserialize<_i0xynk61.CustomIdRelated>(data['data']);
    }
    if (dataClassName == 'DateTimeIdDefaultModel') {
      return deserialize<_ifrvxa90.DateTimeIdDefaultModel>(data['data']);
    }
    if (dataClassName == 'DateTimeIdDefaultPersist') {
      return deserialize<_ihp4odw2.DateTimeIdDefaultPersist>(data['data']);
    }
    if (dataClassName == 'DateTimeIdModel') {
      return deserialize<_iczrutgt.DateTimeIdModel>(data['data']);
    }
    if (dataClassName == 'DurationIdModel') {
      return deserialize<_ipaqbs0q.DurationIdModel>(data['data']);
    }
    if (dataClassName == 'IntIdModel') {
      return deserialize<_irx335o3.IntIdModel>(data['data']);
    }
    if (dataClassName == 'StringIdModel') {
      return deserialize<_izy2ul2j.StringIdModel>(data['data']);
    }
    if (dataClassName == 'StringIdBase') {
      return deserialize<_i9zz7sfv.StringIdBase>(data['data']);
    }
    if (dataClassName == 'UuidIdModel') {
      return deserialize<_iqx2n66g.UuidIdModel>(data['data']);
    }
    if (dataClassName == 'BigIntDefault') {
      return deserialize<_icrmubzc.BigIntDefault>(data['data']);
    }
    if (dataClassName == 'BigIntDefaultMix') {
      return deserialize<_i1xsun18.BigIntDefaultMix>(data['data']);
    }
    if (dataClassName == 'BigIntDefaultModel') {
      return deserialize<_i332rqur.BigIntDefaultModel>(data['data']);
    }
    if (dataClassName == 'BigIntDefaultPersist') {
      return deserialize<_ia4nw21o.BigIntDefaultPersist>(data['data']);
    }
    if (dataClassName == 'BoolDefault') {
      return deserialize<_ilirabmz.BoolDefault>(data['data']);
    }
    if (dataClassName == 'BoolDefaultMix') {
      return deserialize<_iwhzartq.BoolDefaultMix>(data['data']);
    }
    if (dataClassName == 'BoolDefaultModel') {
      return deserialize<_izvr7tnf.BoolDefaultModel>(data['data']);
    }
    if (dataClassName == 'BoolDefaultPersist') {
      return deserialize<_i135uugo.BoolDefaultPersist>(data['data']);
    }
    if (dataClassName == 'DateTimeDefault') {
      return deserialize<_iro0mlkq.DateTimeDefault>(data['data']);
    }
    if (dataClassName == 'DateTimeDefaultMix') {
      return deserialize<_igjm2894.DateTimeDefaultMix>(data['data']);
    }
    if (dataClassName == 'DateTimeDefaultModel') {
      return deserialize<_ivkcoq83.DateTimeDefaultModel>(data['data']);
    }
    if (dataClassName == 'DateTimeDefaultPersist') {
      return deserialize<_iaqar0o9.DateTimeDefaultPersist>(data['data']);
    }
    if (dataClassName == 'DoubleDefault') {
      return deserialize<_izu05ym4.DoubleDefault>(data['data']);
    }
    if (dataClassName == 'DoubleDefaultMix') {
      return deserialize<_iou6kksr.DoubleDefaultMix>(data['data']);
    }
    if (dataClassName == 'DoubleDefaultModel') {
      return deserialize<_i9xv7g6i.DoubleDefaultModel>(data['data']);
    }
    if (dataClassName == 'DoubleDefaultPersist') {
      return deserialize<_iynhhcdw.DoubleDefaultPersist>(data['data']);
    }
    if (dataClassName == 'DurationDefault') {
      return deserialize<_ixvw8l6s.DurationDefault>(data['data']);
    }
    if (dataClassName == 'DurationDefaultMix') {
      return deserialize<_ialx1ytx.DurationDefaultMix>(data['data']);
    }
    if (dataClassName == 'DurationDefaultModel') {
      return deserialize<_i5aouk9m.DurationDefaultModel>(data['data']);
    }
    if (dataClassName == 'DurationDefaultPersist') {
      return deserialize<_ij5e1q2b.DurationDefaultPersist>(data['data']);
    }
    if (dataClassName == 'EnumDefault') {
      return deserialize<_ihqxpva2.EnumDefault>(data['data']);
    }
    if (dataClassName == 'EnumDefaultMix') {
      return deserialize<_iyezrrxn.EnumDefaultMix>(data['data']);
    }
    if (dataClassName == 'EnumDefaultModel') {
      return deserialize<_iw4wb1ju.EnumDefaultModel>(data['data']);
    }
    if (dataClassName == 'EnumDefaultPersist') {
      return deserialize<_i0p9yn0v.EnumDefaultPersist>(data['data']);
    }
    if (dataClassName == 'ByIndexEnum') {
      return deserialize<_i4ekvn16.ByIndexEnum>(data['data']);
    }
    if (dataClassName == 'ByNameEnum') {
      return deserialize<_ihrgmscf.ByNameEnum>(data['data']);
    }
    if (dataClassName == 'DefaultValueEnum') {
      return deserialize<_iirkfcfb.DefaultValueEnum>(data['data']);
    }
    if (dataClassName == 'DefaultException') {
      return deserialize<_iv40kyzq.DefaultException>(data['data']);
    }
    if (dataClassName == 'IntDefault') {
      return deserialize<_i8t3u1nx.IntDefault>(data['data']);
    }
    if (dataClassName == 'IntDefaultMix') {
      return deserialize<_iummzlp0.IntDefaultMix>(data['data']);
    }
    if (dataClassName == 'IntDefaultModel') {
      return deserialize<_i4rypx08.IntDefaultModel>(data['data']);
    }
    if (dataClassName == 'IntDefaultPersist') {
      return deserialize<_imhmhhwa.IntDefaultPersist>(data['data']);
    }
    if (dataClassName == 'StringDefault') {
      return deserialize<_i4d8z6ds.StringDefault>(data['data']);
    }
    if (dataClassName == 'StringDefaultMix') {
      return deserialize<_iu6k5fkj.StringDefaultMix>(data['data']);
    }
    if (dataClassName == 'StringDefaultModel') {
      return deserialize<_ihmqo6od.StringDefaultModel>(data['data']);
    }
    if (dataClassName == 'StringDefaultPersist') {
      return deserialize<_ih6giyf6.StringDefaultPersist>(data['data']);
    }
    if (dataClassName == 'UriDefault') {
      return deserialize<_i2y701qf.UriDefault>(data['data']);
    }
    if (dataClassName == 'UriDefaultMix') {
      return deserialize<_iib8h1yl.UriDefaultMix>(data['data']);
    }
    if (dataClassName == 'UriDefaultModel') {
      return deserialize<_i1to0y5o.UriDefaultModel>(data['data']);
    }
    if (dataClassName == 'UriDefaultPersist') {
      return deserialize<_isi15w9f.UriDefaultPersist>(data['data']);
    }
    if (dataClassName == 'UuidDefault') {
      return deserialize<_ihsadwhl.UuidDefault>(data['data']);
    }
    if (dataClassName == 'UuidDefaultMix') {
      return deserialize<_ignwr848.UuidDefaultMix>(data['data']);
    }
    if (dataClassName == 'UuidDefaultModel') {
      return deserialize<_i15gwzho.UuidDefaultModel>(data['data']);
    }
    if (dataClassName == 'UuidDefaultPersist') {
      return deserialize<_i2v866bf.UuidDefaultPersist>(data['data']);
    }
    if (dataClassName == 'DeferrableRelationInitiallyDeferred') {
      return deserialize<_io8dlrxh.DeferrableRelationInitiallyDeferred>(
        data['data'],
      );
    }
    if (dataClassName == 'DeferrableRelationInitiallyImmediate') {
      return deserialize<_inmfeda2.DeferrableRelationInitiallyImmediate>(
        data['data'],
      );
    }
    if (dataClassName == 'DeferrableRelationParent') {
      return deserialize<_izxfibiy.DeferrableRelationParent>(data['data']);
    }
    if (dataClassName == 'EmptyModel') {
      return deserialize<_i9l9xrkt.EmptyModel>(data['data']);
    }
    if (dataClassName == 'EmptyModelRelationItem') {
      return deserialize<_ikufh0vd.EmptyModelRelationItem>(data['data']);
    }
    if (dataClassName == 'EmptyModelWithTable') {
      return deserialize<_iw4y4x6s.EmptyModelWithTable>(data['data']);
    }
    if (dataClassName == 'RelationEmptyModel') {
      return deserialize<_iy7bezig.RelationEmptyModel>(data['data']);
    }
    if (dataClassName == 'ExceptionDetail') {
      return deserialize<_i1vx2qjs.ExceptionDetail>(data['data']);
    }
    if (dataClassName == 'ExceptionWithData') {
      return deserialize<_is77lrdb.ExceptionWithData>(data['data']);
    }
    if (dataClassName == 'ExceptionWithModelList') {
      return deserialize<_ihvnwbvd.ExceptionWithModelList>(data['data']);
    }
    if (dataClassName == 'ChildClassExplicitColumn') {
      return deserialize<_ikh95zxc.ChildClassExplicitColumn>(data['data']);
    }
    if (dataClassName == 'NonTableParentClass') {
      return deserialize<_i1y2idkw.NonTableParentClass>(data['data']);
    }
    if (dataClassName == 'ModifiedColumnName') {
      return deserialize<_i7hqkfn7.ModifiedColumnName>(data['data']);
    }
    if (dataClassName == 'Department') {
      return deserialize<_ix2lcsu0.Department>(data['data']);
    }
    if (dataClassName == 'Employee') {
      return deserialize<_ixlcmx78.Employee>(data['data']);
    }
    if (dataClassName == 'Contractor') {
      return deserialize<_iw4adtsk.Contractor>(data['data']);
    }
    if (dataClassName == 'Service') {
      return deserialize<_i83a3u3u.Service>(data['data']);
    }
    if (dataClassName == 'TableWithExplicitColumnName') {
      return deserialize<_iox92era.TableWithExplicitColumnName>(data['data']);
    }
    if (dataClassName == 'ImmutableChildObject') {
      return deserialize<_isas41s9.ImmutableChildObject>(data['data']);
    }
    if (dataClassName == 'ImmutableChildObjectWithNoAdditionalFields') {
      return deserialize<_i8ali8rk.ImmutableChildObjectWithNoAdditionalFields>(
        data['data'],
      );
    }
    if (dataClassName == 'ImmutableObject') {
      return deserialize<_ib4436rb.ImmutableObject>(data['data']);
    }
    if (dataClassName == 'ImmutableObjectWithImmutableObject') {
      return deserialize<_i5o8gk0d.ImmutableObjectWithImmutableObject>(
        data['data'],
      );
    }
    if (dataClassName == 'ImmutableObjectWithList') {
      return deserialize<_ifcovr71.ImmutableObjectWithList>(data['data']);
    }
    if (dataClassName == 'ImmutableObjectWithMap') {
      return deserialize<_i7chvx7t.ImmutableObjectWithMap>(data['data']);
    }
    if (dataClassName == 'ImmutableObjectWithMultipleFields') {
      return deserialize<_ijpel12b.ImmutableObjectWithMultipleFields>(
        data['data'],
      );
    }
    if (dataClassName == 'ImmutableObjectWithNoFields') {
      return deserialize<_im6ib46o.ImmutableObjectWithNoFields>(data['data']);
    }
    if (dataClassName == 'ImmutableObjectWithRecord') {
      return deserialize<_iz0jdatm.ImmutableObjectWithRecord>(data['data']);
    }
    if (dataClassName == 'ImmutableObjectWithTable') {
      return deserialize<_ij73d01s.ImmutableObjectWithTable>(data['data']);
    }
    if (dataClassName == 'ImmutableObjectWithTwentyFields') {
      return deserialize<_i6bj8wy3.ImmutableObjectWithTwentyFields>(
        data['data'],
      );
    }
    if (dataClassName == 'ChildClass') {
      return deserialize<_ix35kamj.ChildClass>(data['data']);
    }
    if (dataClassName == 'ChildWithDefault') {
      return deserialize<_ibdvdtnv.ChildWithDefault>(data['data']);
    }
    if (dataClassName == 'ChildClassWithoutId') {
      return deserialize<_i57yjwwl.ChildClassWithoutId>(data['data']);
    }
    if (dataClassName == 'ExtendedAppException') {
      return deserialize<_i4ydso50.ExtendedAppException>(data['data']);
    }
    if (dataClassName == 'BaseAppException') {
      return deserialize<_iw7pve41.BaseAppException>(data['data']);
    }
    if (dataClassName == 'NotFoundException') {
      return deserialize<_iaxkp5y4.NotFoundException>(data['data']);
    }
    if (dataClassName == 'ValidationException') {
      return deserialize<_iaxkp5y4.ValidationException>(data['data']);
    }
    if (dataClassName == 'ParentClass') {
      return deserialize<_io7upog0.ParentClass>(data['data']);
    }
    if (dataClassName == 'GrandparentClass') {
      return deserialize<_i5sz4l10.GrandparentClass>(data['data']);
    }
    if (dataClassName == 'ParentClassWithoutId') {
      return deserialize<_ijexcijb.ParentClassWithoutId>(data['data']);
    }
    if (dataClassName == 'GrandparentClassWithId') {
      return deserialize<_iolet7jc.GrandparentClassWithId>(data['data']);
    }
    if (dataClassName == 'ChildEntity') {
      return deserialize<_i2aipqpt.ChildEntity>(data['data']);
    }
    if (dataClassName == 'BaseEntity') {
      return deserialize<_i9odpwsh.BaseEntity>(data['data']);
    }
    if (dataClassName == 'ParentEntity') {
      return deserialize<_ir6jlp3k.ParentEntity>(data['data']);
    }
    if (dataClassName == 'NonServerOnlyParentClass') {
      return deserialize<_igefthms.NonServerOnlyParentClass>(data['data']);
    }
    if (dataClassName == 'ParentWithDefault') {
      return deserialize<_iitvxe69.ParentWithDefault>(data['data']);
    }
    if (dataClassName == 'PolymorphicGrandChild') {
      return deserialize<_ipndfib1.PolymorphicGrandChild>(data['data']);
    }
    if (dataClassName == 'PolymorphicChild') {
      return deserialize<_i11uofdz.PolymorphicChild>(data['data']);
    }
    if (dataClassName == 'PolymorphicChildContainer') {
      return deserialize<_iqb6eppn.PolymorphicChildContainer>(data['data']);
    }
    if (dataClassName == 'ModulePolymorphicChildContainer') {
      return deserialize<_iw07om20.ModulePolymorphicChildContainer>(
        data['data'],
      );
    }
    if (dataClassName == 'SimilarButNotParent') {
      return deserialize<_icfkf6u0.SimilarButNotParent>(data['data']);
    }
    if (dataClassName == 'PolymorphicParent') {
      return deserialize<_i5oq3fsk.PolymorphicParent>(data['data']);
    }
    if (dataClassName == 'UnrelatedToPolymorphism') {
      return deserialize<_ih2dgm3r.UnrelatedToPolymorphism>(data['data']);
    }
    if (dataClassName == 'SealedGrandChild') {
      return deserialize<_ij7m744x.SealedGrandChild>(data['data']);
    }
    if (dataClassName == 'SealedChild') {
      return deserialize<_ij7m744x.SealedChild>(data['data']);
    }
    if (dataClassName == 'SealedChildOnlyRequired') {
      return deserialize<_iwv9x21d.SealedChildOnlyRequired>(data['data']);
    }
    if (dataClassName == 'SealedListChild') {
      return deserialize<_iot07lpq.SealedListChild>(data['data']);
    }
    if (dataClassName == 'SealedListItem') {
      return deserialize<_i620t4p6.SealedListItem>(data['data']);
    }
    if (dataClassName == 'SealedOtherChild') {
      return deserialize<_ij7m744x.SealedOtherChild>(data['data']);
    }
    if (dataClassName == 'CityWithLongTableName') {
      return deserialize<_iycanyn2.CityWithLongTableName>(data['data']);
    }
    if (dataClassName == 'OrganizationWithLongTableName') {
      return deserialize<_ifbzwpkm.OrganizationWithLongTableName>(data['data']);
    }
    if (dataClassName == 'PersonWithLongTableName') {
      return deserialize<_iy2gklrg.PersonWithLongTableName>(data['data']);
    }
    if (dataClassName == 'MaxFieldName') {
      return deserialize<_i37b4f1x.MaxFieldName>(data['data']);
    }
    if (dataClassName == 'LongImplicitIdField') {
      return deserialize<_ilm8ux21.LongImplicitIdField>(data['data']);
    }
    if (dataClassName == 'LongImplicitIdFieldCollection') {
      return deserialize<_i5zyye9l.LongImplicitIdFieldCollection>(data['data']);
    }
    if (dataClassName == 'RelationToMultipleMaxFieldName') {
      return deserialize<_irdava0x.RelationToMultipleMaxFieldName>(
        data['data'],
      );
    }
    if (dataClassName == 'UserNote') {
      return deserialize<_i14q426c.UserNote>(data['data']);
    }
    if (dataClassName == 'UserNoteCollection') {
      return deserialize<_i0cmztzz.UserNoteCollection>(data['data']);
    }
    if (dataClassName == 'UserNoteCollectionWithALongName') {
      return deserialize<_ivgcl1bh.UserNoteCollectionWithALongName>(
        data['data'],
      );
    }
    if (dataClassName == 'UserNoteWithALongName') {
      return deserialize<_i7zqea9a.UserNoteWithALongName>(data['data']);
    }
    if (dataClassName == 'MultipleMaxFieldName') {
      return deserialize<_ify1vf7h.MultipleMaxFieldName>(data['data']);
    }
    if (dataClassName == 'City') {
      return deserialize<_i0i33txy.City>(data['data']);
    }
    if (dataClassName == 'Organization') {
      return deserialize<_iffzpgud.Organization>(data['data']);
    }
    if (dataClassName == 'Person') {
      return deserialize<_i9x7ls0c.Person>(data['data']);
    }
    if (dataClassName == 'BleedChild') {
      return deserialize<_iepu1h7u.BleedChild>(data['data']);
    }
    if (dataClassName == 'BleedRoot') {
      return deserialize<_ipkncx5k.BleedRoot>(data['data']);
    }
    if (dataClassName == 'FkRelationCompany') {
      return deserialize<_icno6wzp.FkRelationCompany>(data['data']);
    }
    if (dataClassName == 'FkRelationEmployee') {
      return deserialize<_is64bt6d.FkRelationEmployee>(data['data']);
    }
    if (dataClassName == 'FkRelationOffice') {
      return deserialize<_iu6o6gsh.FkRelationOffice>(data['data']);
    }
    if (dataClassName == 'GeneratedRelationCompany') {
      return deserialize<_ilvqc6dx.GeneratedRelationCompany>(data['data']);
    }
    if (dataClassName == 'GeneratedRelationEmployee') {
      return deserialize<_i3ralext.GeneratedRelationEmployee>(data['data']);
    }
    if (dataClassName == 'GeneratedRelationOffice') {
      return deserialize<_isfv2yco.GeneratedRelationOffice>(data['data']);
    }
    if (dataClassName == 'Course') {
      return deserialize<_iy2buo88.Course>(data['data']);
    }
    if (dataClassName == 'Enrollment') {
      return deserialize<_i8v11x6h.Enrollment>(data['data']);
    }
    if (dataClassName == 'Student') {
      return deserialize<_ig5mtn0e.Student>(data['data']);
    }
    if (dataClassName == 'ObjectUser') {
      return deserialize<_ian3gu05.ObjectUser>(data['data']);
    }
    if (dataClassName == 'ParentUser') {
      return deserialize<_i1h6ufx7.ParentUser>(data['data']);
    }
    if (dataClassName == 'Arena') {
      return deserialize<_ikwieien.Arena>(data['data']);
    }
    if (dataClassName == 'Player') {
      return deserialize<_ip8wmh4s.Player>(data['data']);
    }
    if (dataClassName == 'Team') {
      return deserialize<_ifa5hwxy.Team>(data['data']);
    }
    if (dataClassName == 'Comment') {
      return deserialize<_ii7cxuye.Comment>(data['data']);
    }
    if (dataClassName == 'Customer') {
      return deserialize<_i1nwi4iv.Customer>(data['data']);
    }
    if (dataClassName == 'Book') {
      return deserialize<_if51mnnb.Book>(data['data']);
    }
    if (dataClassName == 'Chapter') {
      return deserialize<_itdsc4u0.Chapter>(data['data']);
    }
    if (dataClassName == 'Order') {
      return deserialize<_is5jy3ez.Order>(data['data']);
    }
    if (dataClassName == 'Address') {
      return deserialize<_i6uupgbr.Address>(data['data']);
    }
    if (dataClassName == 'Citizen') {
      return deserialize<_igeuyxnu.Citizen>(data['data']);
    }
    if (dataClassName == 'Company') {
      return deserialize<_if6srpch.Company>(data['data']);
    }
    if (dataClassName == 'Town') {
      return deserialize<_igjnmbwc.Town>(data['data']);
    }
    if (dataClassName == 'Blocking') {
      return deserialize<_ic5jbe8i.Blocking>(data['data']);
    }
    if (dataClassName == 'Member') {
      return deserialize<_ijj92mp1.Member>(data['data']);
    }
    if (dataClassName == 'Cat') {
      return deserialize<_ib9keugy.Cat>(data['data']);
    }
    if (dataClassName == 'Post') {
      return deserialize<_iyh1zt5l.Post>(data['data']);
    }
    if (dataClassName == 'ModuleDatatype') {
      return deserialize<_ikm3lhvl.ModuleDatatype>(data['data']);
    }
    if (dataClassName == 'MyFeatureModel') {
      return deserialize<_i6x889hl.MyFeatureModel>(data['data']);
    }
    if (dataClassName == 'MyTriggerType') {
      return deserialize<_i47v6vne.MyTriggerType>(data['data']);
    }
    if (dataClassName == 'Nullability') {
      return deserialize<_il5sr7xc.Nullability>(data['data']);
    }
    if (dataClassName == 'NullsDistinctData') {
      return deserialize<_iz2gvrid.NullsDistinctData>(data['data']);
    }
    if (dataClassName == 'ObjectFieldPersist') {
      return deserialize<_i9ffbppf.ObjectFieldPersist>(data['data']);
    }
    if (dataClassName == 'ObjectFieldScopes') {
      return deserialize<_iahgl0he.ObjectFieldScopes>(data['data']);
    }
    if (dataClassName == 'ObjectWithBit') {
      return deserialize<_ioxr67zo.ObjectWithBit>(data['data']);
    }
    if (dataClassName == 'ObjectWithByteData') {
      return deserialize<_iz58zhle.ObjectWithByteData>(data['data']);
    }
    if (dataClassName == 'ObjectWithCustomClass') {
      return deserialize<_i6zp404a.ObjectWithCustomClass>(data['data']);
    }
    if (dataClassName == 'ObjectWithDuration') {
      return deserialize<_ijtijns8.ObjectWithDuration>(data['data']);
    }
    if (dataClassName == 'ObjectWithDynamic') {
      return deserialize<_i9hzn3wb.ObjectWithDynamic>(data['data']);
    }
    if (dataClassName == 'ObjectWithEnum') {
      return deserialize<_ip2vqluy.ObjectWithEnum>(data['data']);
    }
    if (dataClassName == 'ObjectWithEnumEnhanced') {
      return deserialize<_iwdrmoge.ObjectWithEnumEnhanced>(data['data']);
    }
    if (dataClassName == 'ObjectWithGeographyGeometryCollection') {
      return deserialize<_io7bb4tk.ObjectWithGeographyGeometryCollection>(
        data['data'],
      );
    }
    if (dataClassName == 'ObjectWithGeographyLineString') {
      return deserialize<_icdfatkc.ObjectWithGeographyLineString>(data['data']);
    }
    if (dataClassName == 'ObjectWithGeographyPoint') {
      return deserialize<_i2wdw9b4.ObjectWithGeographyPoint>(data['data']);
    }
    if (dataClassName == 'ObjectWithGeographyPolygon') {
      return deserialize<_ignhorhm.ObjectWithGeographyPolygon>(data['data']);
    }
    if (dataClassName == 'ObjectWithHalfVector') {
      return deserialize<_iy6ksgxz.ObjectWithHalfVector>(data['data']);
    }
    if (dataClassName == 'ObjectWithIndex') {
      return deserialize<_inemzov5.ObjectWithIndex>(data['data']);
    }
    if (dataClassName == 'ObjectWithJsonb') {
      return deserialize<_ihyvenpw.ObjectWithJsonb>(data['data']);
    }
    if (dataClassName == 'ObjectWithJsonbClassLevel') {
      return deserialize<_i4p0t2g0.ObjectWithJsonbClassLevel>(data['data']);
    }
    if (dataClassName == 'ObjectWithMaps') {
      return deserialize<_i26q9u41.ObjectWithMaps>(data['data']);
    }
    if (dataClassName == 'ObjectWithNullableCustomClass') {
      return deserialize<_i2qtgitl.ObjectWithNullableCustomClass>(data['data']);
    }
    if (dataClassName == 'ObjectWithObject') {
      return deserialize<_i4hr2e9p.ObjectWithObject>(data['data']);
    }
    if (dataClassName == 'ObjectWithParent') {
      return deserialize<_io0t3u2c.ObjectWithParent>(data['data']);
    }
    if (dataClassName == 'ObjectWithSealedClass') {
      return deserialize<_im4j7lpz.ObjectWithSealedClass>(data['data']);
    }
    if (dataClassName == 'ObjectWithSealedException') {
      return deserialize<_itdevv9e.ObjectWithSealedException>(data['data']);
    }
    if (dataClassName == 'ObjectWithSelfParent') {
      return deserialize<_ihluvkmz.ObjectWithSelfParent>(data['data']);
    }
    if (dataClassName == 'ObjectWithSparseVector') {
      return deserialize<_i8t20dyr.ObjectWithSparseVector>(data['data']);
    }
    if (dataClassName == 'ObjectWithTrgm') {
      return deserialize<_imx80w87.ObjectWithTrgm>(data['data']);
    }
    if (dataClassName == 'ObjectWithUuid') {
      return deserialize<_iusk9w05.ObjectWithUuid>(data['data']);
    }
    if (dataClassName == 'ObjectWithVector') {
      return deserialize<_itmc4j9i.ObjectWithVector>(data['data']);
    }
    if (dataClassName == 'Record') {
      return deserialize<_ificmsie.Record>(data['data']);
    }
    if (dataClassName == 'RelatedUniqueData') {
      return deserialize<_i2aw39a6.RelatedUniqueData>(data['data']);
    }
    if (dataClassName == 'ExceptionWithRequiredField') {
      return deserialize<_iiggggl6.ExceptionWithRequiredField>(data['data']);
    }
    if (dataClassName == 'ModelWithRequiredField') {
      return deserialize<_iv7egjxb.ModelWithRequiredField>(data['data']);
    }
    if (dataClassName == 'ScopeNoneFields') {
      return deserialize<_ixhyrkj6.ScopeNoneFields>(data['data']);
    }
    if (dataClassName == 'ScopeServerOnlyFieldChild') {
      return deserialize<_igfnl8bc.ScopeServerOnlyFieldChild>(data['data']);
    }
    if (dataClassName == 'ScopeServerOnlyField') {
      return deserialize<_it7f5mv0.ScopeServerOnlyField>(data['data']);
    }
    if (dataClassName == 'DefaultServerOnlyClass') {
      return deserialize<_i8lxkh3j.DefaultServerOnlyClass>(data['data']);
    }
    if (dataClassName == 'DefaultServerOnlyEnum') {
      return deserialize<_i96dkulb.DefaultServerOnlyEnum>(data['data']);
    }
    if (dataClassName == 'NotServerOnlyClass') {
      return deserialize<_ilb1g1z5.NotServerOnlyClass>(data['data']);
    }
    if (dataClassName == 'NotServerOnlyEnum') {
      return deserialize<_ik117x9c.NotServerOnlyEnum>(data['data']);
    }
    if (dataClassName == 'ServerOnlyClassField') {
      return deserialize<_izzkyevr.ServerOnlyClassField>(data['data']);
    }
    if (dataClassName == 'ServerOnlyDefault') {
      return deserialize<_iy81tiee.ServerOnlyDefault>(data['data']);
    }
    if (dataClassName == 'SessionAuthInfo') {
      return deserialize<_iz7kinop.SessionAuthInfo>(data['data']);
    }
    if (dataClassName == 'SharedModelContainer') {
      return deserialize<_icmi6q0i.SharedModelContainer>(data['data']);
    }
    if (dataClassName == 'SharedModelSubclass') {
      return deserialize<_iu5vt3uc.SharedModelSubclass>(data['data']);
    }
    if (dataClassName == 'SimpleData') {
      return deserialize<_i0zisc0t.SimpleData>(data['data']);
    }
    if (dataClassName == 'SimpleDataList') {
      return deserialize<_iyexv7xa.SimpleDataList>(data['data']);
    }
    if (dataClassName == 'SimpleDataMap') {
      return deserialize<_iu6b143l.SimpleDataMap>(data['data']);
    }
    if (dataClassName == 'SimpleDataObject') {
      return deserialize<_ikkvbzqw.SimpleDataObject>(data['data']);
    }
    if (dataClassName == 'SimpleDateTime') {
      return deserialize<_i1duz4kf.SimpleDateTime>(data['data']);
    }
    if (dataClassName == 'ModelInSubfolder') {
      return deserialize<_il2trryf.ModelInSubfolder>(data['data']);
    }
    if (dataClassName == 'TestEnum') {
      return deserialize<_ionapfu9.TestEnum>(data['data']);
    }
    if (dataClassName == 'TestEnumDefaultSerialization') {
      return deserialize<_icplrpi3.TestEnumDefaultSerialization>(data['data']);
    }
    if (dataClassName == 'TestEnumEnhanced') {
      return deserialize<_it39smib.TestEnumEnhanced>(data['data']);
    }
    if (dataClassName == 'TestEnumEnhancedByName') {
      return deserialize<_izw460bh.TestEnumEnhancedByName>(data['data']);
    }
    if (dataClassName == 'TestEnumStringified') {
      return deserialize<_i7liykk2.TestEnumStringified>(data['data']);
    }
    if (dataClassName == 'Types') {
      return deserialize<_iwxwszsz.Types>(data['data']);
    }
    if (dataClassName == 'TypesList') {
      return deserialize<_irfb5ten.TypesList>(data['data']);
    }
    if (dataClassName == 'TypesMap') {
      return deserialize<_i81vljk7.TypesMap>(data['data']);
    }
    if (dataClassName == 'TypesRecord') {
      return deserialize<_irmygd7t.TypesRecord>(data['data']);
    }
    if (dataClassName == 'TypesSet') {
      return deserialize<_iiutqksg.TypesSet>(data['data']);
    }
    if (dataClassName == 'TypesSetRequired') {
      return deserialize<_ir494j8f.TypesSetRequired>(data['data']);
    }
    if (dataClassName == 'UniqueData') {
      return deserialize<_iufhyrjh.UniqueData>(data['data']);
    }
    if (dataClassName == 'UniqueDataWithNonPersist') {
      return deserialize<_ip8yzqii.UniqueDataWithNonPersist>(data['data']);
    }
    if (dataClassName == 'UpsertTestModel') {
      return deserialize<_iwbeyn4p.UpsertTestModel>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth.')) {
      return _i312scxx.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(15),
      });
    }
    if (dataClassName.startsWith('serverpod_test_module.')) {
      return _i89s5423.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(22),
      });
    }
    if (dataClassName.startsWith('serverpod_test_shared_module.')) {
      return _iyerxm0e.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(29),
      });
    }
    if (dataClassName.startsWith('serverpod_test_shared.')) {
      return _ilwf0zl1.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(22),
      });
    }
    if (dataClassName == 'List<int>') {
      return deserialize<List<int>>(data['data']);
    }
    if (dataClassName == 'List<SimpleData>') {
      return deserialize<List<_i68e2f8e.SimpleData>>(data['data']);
    }
    if (dataClassName == 'List<serverpod_auth.UserInfo>') {
      return deserialize<List<_i312scxx.UserInfo>>(data['data']);
    }
    if (dataClassName == 'List<SimpleData>?') {
      return deserialize<List<_i68e2f8e.SimpleData>?>(data['data']);
    }
    if (dataClassName == 'List<SimpleData?>') {
      return deserialize<List<_i68e2f8e.SimpleData?>>(data['data']);
    }
    if (dataClassName == 'Set<int>') {
      return deserialize<Set<int>>(data['data']);
    }
    if (dataClassName == 'Set<SimpleData>') {
      return deserialize<Set<_i68e2f8e.SimpleData>>(data['data']);
    }
    if (dataClassName == 'List<Set<SimpleData>>') {
      return deserialize<List<Set<_i68e2f8e.SimpleData>>>(data['data']);
    }
    if (dataClassName == '(String,PolymorphicParent)') {
      return deserialize<(String, _itefpq8v.PolymorphicParent)>(data['data']);
    }
    if (dataClassName == '(int?,)?') {
      return deserialize<(int?,)?>(data['data']);
    }
    if (dataClassName ==
        'List<((int,String),{(SimpleData,double) namedSubRecord})?>?') {
      return deserialize<
        List<((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})?>?
      >(data['data']);
    }
    if (dataClassName ==
        '(int?,serverpod_test_module.ProjectStreamingClass?)') {
      return deserialize<(int?, _i89s5423.ProjectStreamingClass?)>(
        data['data'],
      );
    }
    if (dataClassName ==
        '(String,(Map<String,int>,{bool flag,SimpleData simpleData}))') {
      return deserialize<
        (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )
      >(data['data']);
    }
    if (dataClassName == 'List<(String,int)>') {
      return deserialize<List<(String, int)>>(data['data']);
    }
    if (dataClassName ==
        '(String,(Map<String,int>,{bool flag,SimpleData simpleData}))?') {
      return deserialize<
        (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )?
      >(data['data']);
    }
    if (dataClassName == 'List<(String,int)>?') {
      return deserialize<List<(String, int)>?>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _i312scxx.Protocol().registerHostProtocol('serverpod_test', this);
    _i89s5423.Protocol().registerHostProtocol('serverpod_test', this);
    _iyerxm0e.Protocol().registerHostProtocol('serverpod_test', this);
    _ilwf0zl1.Protocol().registerHostProtocol('serverpod_test', this);
  }

  @override
  String getModuleName() => 'serverpod_test';

  /// Wraps serialized data with its class name so that it can be deserialized
  /// with [deserializeByClassName].
  ///
  /// Records and containers containing records will be return in their JSON representation in the returned map.
  @override
  Map<String, dynamic> wrapWithClassName(Object? data) {
    /// In case the value (to be streamed) contains a record or potentially empty non-String-keyed Map, we need to map it before it reaches the underlying JSON encode
    if (data != null && (data is Iterable || data is Map)) {
      return {
        'className': getClassNameForObject(data)!,
        'data': mapContainerToJson(data),
      };
    } else if (data is Record) {
      return {
        'className': getClassNameForObject(data)!,
        'data': mapRecordToJson(data),
      };
    }

    return super.wrapWithClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    if (record is (Map<int, String>, String)) {
      return {
        "p": [
          mapContainerToJson(record.$1),
          record.$2,
        ],
      };
    }
    if (record is (Map<int, int>,)) {
      return {
        "p": [
          mapContainerToJson(record.$1),
        ],
      };
    }
    if (record is (int, BigInt)) {
      return {
        "p": [
          record.$1,
          record.$2.toJson(),
        ],
      };
    }
    if (record is (String, _itefpq8v.PolymorphicParent)) {
      return {
        "p": [
          record.$1,
          record.$2.toJson(),
        ],
      };
    }
    if (record is (int,)) {
      return {
        "p": [
          record.$1,
        ],
      };
    }
    if (record is (int?,)) {
      return {
        "p": [
          record.$1,
        ],
      };
    }
    if (record is (int, String)) {
      return {
        "p": [
          record.$1,
          record.$2,
        ],
      };
    }
    if (record is (int, _i68e2f8e.SimpleData)) {
      return {
        "p": [
          record.$1,
          record.$2.toJson(),
        ],
      };
    }
    if (record is (List<_i68e2f8e.SimpleData>, int)) {
      return {
        "p": [
          record.$1.toJson(),
          record.$2,
        ],
      };
    }
    if (record is (Map<String, int>,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (Set<(int,)>,)) {
      return {
        "p": [
          mapContainerToJson(record.$1),
        ],
      };
    }
    if (record is ({int number, String text})) {
      return {
        "n": {
          "number": record.number,
          "text": record.text,
        },
      };
    }
    if (record is ({_i68e2f8e.SimpleData data, int number})) {
      return {
        "n": {
          "data": record.data.toJson(),
          "number": record.number,
        },
      };
    }
    if (record is ({_i68e2f8e.SimpleData? data, int? number})) {
      return {
        "n": {
          "data": record.data?.toJson(),
          "number": record.number,
        },
      };
    }
    if (record is ({int count, List<_i68e2f8e.SimpleData>? rows})) {
      return {
        "n": {
          "count": record.count,
          "rows": record.rows?.toJson(),
        },
      };
    }
    if (record is ({Map<int, int> intIntMap})) {
      return {
        "n": {
          "intIntMap": mapContainerToJson(record.intIntMap),
        },
      };
    }
    if (record is ({Set<(bool,)> boolSet})) {
      return {
        "n": {
          "boolSet": mapContainerToJson(record.boolSet),
        },
      };
    }
    if (record is (bool,)) {
      return {
        "p": [
          record.$1,
        ],
      };
    }
    if (record is (Map<(Map<int, String>, String), String>,)) {
      return {
        "p": [
          mapContainerToJson(record.$1),
        ],
      };
    }
    if (record is (int, {_i68e2f8e.SimpleData data})) {
      return {
        "p": [
          record.$1,
        ],
        "n": {
          "data": record.data.toJson(),
        },
      };
    }
    if (record is (String, int)) {
      return {
        "p": [
          record.$1,
          record.$2,
        ],
      };
    }
    if (record is ({(_i68e2f8e.SimpleData, double) namedSubRecord})) {
      return {
        "n": {
          "namedSubRecord": mapRecordToJson(record.namedSubRecord),
        },
      };
    }
    if (record is (_i68e2f8e.SimpleData, double)) {
      return {
        "p": [
          record.$1.toJson(),
          record.$2,
        ],
      };
    }
    if (record is ({(_i68e2f8e.SimpleData, double)? namedSubRecord})) {
      return {
        "n": {
          "namedSubRecord": mapRecordToJson(record.namedSubRecord),
        },
      };
    }
    if (record
        is ((int, String), {(_i68e2f8e.SimpleData, double) namedSubRecord})) {
      return {
        "p": [
          mapRecordToJson(record.$1),
        ],
        "n": {
          "namedSubRecord": mapRecordToJson(record.namedSubRecord),
        },
      };
    }
    if (record is (int?, _i89s5423.ProjectStreamingClass?)) {
      return {
        "p": [
          record.$1,
          record.$2?.toJson(),
        ],
      };
    }
    if (record is (String, (int, bool))) {
      return {
        "p": [
          record.$1,
          mapRecordToJson(record.$2),
        ],
      };
    }
    if (record is (int, bool)) {
      return {
        "p": [
          record.$1,
          record.$2,
        ],
      };
    }
    if (record
        is (
          String,
          (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData}),
        )) {
      return {
        "p": [
          record.$1,
          mapRecordToJson(record.$2),
        ],
      };
    }
    if (record
        is (Map<String, int>, {bool flag, _i68e2f8e.SimpleData simpleData})) {
      return {
        "p": [
          record.$1.toJson(),
        ],
        "n": {
          "flag": record.flag,
          "simpleData": record.simpleData.toJson(),
        },
      };
    }
    if (record is (int, String)) {
      return {
        "p": [
          record.$1,
          record.$2,
        ],
      };
    }
    if (record is (_i89s5423.ModuleClass,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (bool,)) {
      return {
        "p": [
          record.$1,
        ],
      };
    }
    if (record is (_i7liykk2.TestEnumStringified,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (_il5sr7xc.Nullability,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is ({_i7liykk2.TestEnumStringified value})) {
      return {
        "n": {
          "value": record.value.toJson(),
        },
      };
    }
    if (record is ({_i89s5423.ModuleClass value})) {
      return {
        "n": {
          "value": record.value.toJson(),
        },
      };
    }
    if (record is ({_il5sr7xc.Nullability value})) {
      return {
        "n": {
          "value": record.value.toJson(),
        },
      };
    }
    if (record is (String, {Uri? optionalUri})) {
      return {
        "p": [
          record.$1,
        ],
        "n": {
          "optionalUri": record.optionalUri?.toJson(),
        },
      };
    }
    if (record is (_ionapfu9.TestEnum,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (String,)) {
      return {
        "p": [
          record.$1,
        ],
      };
    }
    if (record is (double,)) {
      return {
        "p": [
          record.$1,
        ],
      };
    }
    if (record is (DateTime,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (_idt.ByteData,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (Duration,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (_isc.UuidValue,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (Uri,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (BigInt,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (List<int>,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (Map<int, int>,)) {
      return {
        "p": [
          mapContainerToJson(record.$1),
        ],
      };
    }
    if (record is (Set<int>,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is (_i0zisc0t.SimpleData,)) {
      return {
        "p": [
          record.$1.toJson(),
        ],
      };
    }
    if (record is ({_i0zisc0t.SimpleData namedModel})) {
      return {
        "n": {
          "namedModel": record.namedModel.toJson(),
        },
      };
    }
    if (record is (_i0zisc0t.SimpleData, {_i0zisc0t.SimpleData namedModel})) {
      return {
        "p": [
          record.$1.toJson(),
        ],
        "n": {
          "namedModel": record.namedModel.toJson(),
        },
      };
    }
    if (record is ((int, String), {(int, String) namedNestedRecord})) {
      return {
        "p": [
          mapRecordToJson(record.$1),
        ],
        "n": {
          "namedNestedRecord": mapRecordToJson(record.namedNestedRecord),
        },
      };
    }
    if (record
        is (
          (List<(_i0zisc0t.SimpleData,)>,), {
          (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)
          namedNestedRecord,
        })) {
      return {
        "p": [
          mapRecordToJson(record.$1),
        ],
        "n": {
          "namedNestedRecord": mapRecordToJson(record.namedNestedRecord),
        },
      };
    }
    if (record is (List<(_i0zisc0t.SimpleData,)>,)) {
      return {
        "p": [
          mapContainerToJson(record.$1),
        ],
      };
    }
    if (record is (_i0zisc0t.SimpleData, Map<String, _i0zisc0t.SimpleData>)) {
      return {
        "p": [
          record.$1.toJson(),
          record.$2.toJson(),
        ],
      };
    }
    try {
      return _i312scxx.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i89s5423.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iyerxm0e.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }

  /// Maps container types (like [List], [Map], [Set]) containing
  /// [Record]s or non-String-keyed [Map]s to their JSON representation.
  ///
  /// It should not be called for [SerializableModel] types. These
  /// handle the "[Record] in container" mapping internally already.
  ///
  /// It is only supposed to be called from generated protocol code.
  ///
  /// Returns either a `List<dynamic>` (for List, Sets, and Maps with
  /// non-String keys) or a `Map<String, dynamic>` in case the input was
  /// a `Map<String, …>`.
  Object? mapContainerToJson(Object obj) {
    if (obj is! Iterable && obj is! Map) {
      throw ArgumentError.value(
        obj,
        'obj',
        'The object to serialize should be of type List, Map, or Set',
      );
    }

    dynamic mapIfNeeded(Object? obj) {
      return switch (obj) {
        Record record => mapRecordToJson(record),
        Iterable iterable => mapContainerToJson(iterable),
        Map map => mapContainerToJson(map),
        Object? value => value,
      };
    }

    switch (obj) {
      case Map<String, dynamic>():
        return {
          for (var entry in obj.entries) entry.key: mapIfNeeded(entry.value),
        };
      case Map():
        return [
          for (var entry in obj.entries)
            {
              'k': mapIfNeeded(entry.key),
              'v': mapIfNeeded(entry.value),
            },
        ];

      case Iterable():
        return [
          for (var e in obj) mapIfNeeded(e),
        ];
    }

    return obj;
  }
}
