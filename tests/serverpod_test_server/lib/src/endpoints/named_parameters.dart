import 'package:serverpod/serverpod.dart';

class NamedParametersEndpoint extends Endpoint {
  Future<bool> namedParametersMethod(
    Session session, {
    required int namedInt,
    int intWithDefaultValue = 42,
    int? nullableInt,
    int? nullableIntWithDefaultValue = 42,
  }) async {
    return true;
  }

  Future<bool> namedParametersMethodEqualInts(
    Session session, {
    required int namedInt,
    int? nullableInt,
  }) async {
    return namedInt == nullableInt;
  }

  Future<int> echoIntWithDefaultValue(
    Session session, {
    int value = 42,
  }) async {
    return value;
  }

  Future<int?> echoNullableIntWithDefaultValue(
    Session session, {
    int? value = 42,
  }) async {
    return value;
  }
}
