@TestOn('browser')
library;

import 'dart:async';

import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';
import 'package:serverpod_offline_sync_test_client/serverpod_offline_sync_test_client.dart';
import 'package:test/test.dart';

void main() {
  late OfflineSyncDatabaseSession session;

  setUp(() async {
    final user = const Uuid().v7obj();
    session = await Client('http://localhost:8081/').createSyncSession(
      'watch-$user.db',
      persistentUserId: user,
    );
    await session.db.initialize();
  });

  tearDown(() async {
    await session.close();
  });

  group(
    'Given a web watch subscribed inside a write transaction, '
    'when the transaction commits a city and its citizen,',
    () {
      late City city;
      late List<City> result;

      setUp(() async {
        late StreamIterator<List<City>> events;
        late Future<List<City>> first;

        await session.db.transaction((tx) async {
          city = await City.db.insertRow(session, City(name: 'City'), transaction: tx);
          await Person.db.insertRow(
            session,
            Person(name: 'Citizen', cityId: city.id),
            transaction: tx,
          );
          events = StreamIterator(
            City.db.watch(
              session,
              include: City.include(citizens: Person.includeList()),
              throttle: null,
            ),
          );
          addTearDown(events.cancel);
          first = _next(events);
        });
        result = await first;
        if (result.isEmpty) result = await _next(events);
      });

      test('then the watch reads the committed city outside the transaction lock.', () {
        expect(result.single.id, city.id);
      });

      test('then the included citizen is read with it.', () {
        expect(result.single.citizens!.single.name, 'Citizen');
      });
    },
  );

  group('Given an active web watch of one person,', () {
    late Person person;
    late List<List<Person>> events;
    late Completer<void> emptied;

    setUp(() async {
      person = await Person.db.insertRow(session, Person(name: 'Person'));
      events = [];
      final initial = Completer<void>();
      emptied = Completer<void>();
      final subscription = Person.db.watch(session, throttle: null).listen((rows) {
        events.add(rows);
        if (!initial.isCompleted) initial.complete();
        if (rows.isEmpty && !emptied.isCompleted) emptied.complete();
      });
      addTearDown(subscription.cancel);
      await initial.future.timeout(const Duration(seconds: 10));
    });

    group(
      'when a standalone metadata update hides the person before an unrelated city write,',
      () {
        late int afterHide;

        setUp(() async {
          await session.db.unsafeExecute(
            'UPDATE "crdt_data_rows" '
            'SET "visibility" = ${CrdtDataRowVisibility.foreignKeyCascade.index}',
          );
          await emptied.future.timeout(const Duration(seconds: 10));
          await Future<void>.delayed(const Duration(milliseconds: 150));
          afterHide = events.length;
          await City.db.insertRow(session, City(name: 'Unrelated'));
          await Future<void>.delayed(const Duration(milliseconds: 150));
        });

        test('then visibility refreshes without the person.', () {
          expect(events.first.single.id, person.id);
          expect(events.last, isEmpty);
        });

        test('then metadata filtering resumes for the unrelated city write.', () {
          expect(events, hasLength(afterHide));
        });
      },
    );

    group('when an unrelated city commits followed by a person deletion,', () {
      late int beforeCity;
      late List<List<Person>> afterCity;

      setUp(() async {
        await Future<void>.delayed(const Duration(milliseconds: 150));
        beforeCity = events.length;

        await City.db.insertRow(session, City(name: 'Unrelated'));
        await Future<void>.delayed(const Duration(milliseconds: 150));
        afterCity = List.of(events);
        await Person.db.deleteRow(session, person);
        await emptied.future.timeout(const Duration(seconds: 10));
      });

      test('then the unrelated city does not refresh the watch.', () {
        expect(afterCity, hasLength(beforeCity));
      });

      test('then only the deletion refreshes the watch.', () {
        expect(events, hasLength(beforeCity + 1));
        expect(events.first.single.id, person.id);
        expect(events.last, isEmpty);
      });
    });
  });
}

Future<T> _next<T>(StreamIterator<T> events) async {
  if (!await events.moveNext().timeout(const Duration(seconds: 10))) {
    throw StateError('Watch ended before its expected emission.');
  }
  return events.current;
}
