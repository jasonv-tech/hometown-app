import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';

void main() {
  late AppDatabase db;
  late CustomersRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = CustomersRepository(db, Outbox(db), 'local_test');
  });

  tearDown(() => db.close());

  test('create writes to Drift and enqueues one outbox entry', () async {
    final result = await repo.create(
      firstName: 'Emily',
      lastName: 'Torres',
      phone: '555-0100',
    );

    expect(result, isA<Success<int>>());
    final rows = await repo.watchAll().first;
    expect(rows, hasLength(1));
    expect(rows.single.firstName, 'Emily');
    expect(rows.single.phone, '555-0100');

    final pending = await db.pendingOutbox();
    expect(pending.single.operation, 'customer.create');
  });

  test('update bumps the row and enqueues an update op', () async {
    await repo.create(firstName: 'Frances');
    final c = (await repo.watchAll().first).single;

    final updated = await repo.update(c.copyWith(phone: const Value('555-1')));
    expect(updated, isA<Success<Unit>>());

    final ops = (await db.pendingOutbox()).map((e) => e.operation).toList();
    expect(ops, contains('customer.update'));
  });

  test('delete removes the customer locally', () async {
    await repo.create(firstName: 'Maria');
    final c = (await repo.watchAll().first).single;

    await repo.delete(c);

    expect(await repo.watchAll().first, isEmpty);
  });
  // Jason, on the auto-fill job creator: "The AI wont pull the person's name,
  // phone number, etc. from the conversation and populate the that info in the
  // appointment card. I think there is a different system that handles the
  // name and phone number." He was right — the parse produced strings and the
  // customer is a record, and nothing bridged the two, so the details were
  // appended to the notes as prose and the customer field stayed empty.
  group('findOrCreateFromContact', () {
    test('creates the customer a pasted conversation is about', () async {
      final id = await repo.findOrCreateFromContact(
        name: 'Sarah Miller',
        phone: '(228) 555-0143',
      );

      expect(id, isNotNull);
      final rows = await repo.watchAll().first;
      expect(rows.single.firstName, 'Sarah');
      expect(rows.single.lastName, 'Miller');
      expect(rows.single.phone, '(228) 555-0143');
    });

    test('a regular customer keeps one file, however the number is written',
        () async {
      await repo.create(firstName: 'Sarah', phone: '+1 228-555-0143');
      final id = await repo.findOrCreateFromContact(
        name: 'Sarah Miller',
        phone: '(228) 555 0143',
      );

      final rows = await repo.watchAll().first;
      expect(rows, hasLength(1), reason: 'same ten digits, same person');
      expect(id, rows.single.id);
    });

    test('an exact name match is reused when there is no phone', () async {
      await repo.create(firstName: 'Marcus', lastName: 'Webb');
      final id = await repo.findOrCreateFromContact(name: 'Marcus Webb');

      expect(await repo.watchAll().first, hasLength(1));
      expect(id, isNotNull);
    });

    test('a different person with the same first name is not merged', () async {
      await repo.create(firstName: 'Marcus', lastName: 'Webb');
      await repo.findOrCreateFromContact(name: 'Marcus Delgado');

      expect(
        await repo.watchAll().first,
        hasLength(2),
        reason: 'merging two customers is worse than a duplicate',
      );
    });

    test('a phone with no name still becomes a contact', () async {
      final id = await repo.findOrCreateFromContact(phone: '228-555-0199');

      expect(id, isNotNull);
      final rows = await repo.watchAll().first;
      expect(rows.single.phone, '228-555-0199');
    });

    test('nothing to go on attaches nobody', () async {
      expect(await repo.findOrCreateFromContact(), isNull);
      expect(await repo.findOrCreateFromContact(name: '  ', phone: ''), isNull);
      expect(await repo.watchAll().first, isEmpty);
    });

    test('the created customer syncs to the cloud like any other', () async {
      await repo.findOrCreateFromContact(name: 'Dana Whitfield', phone: '5550001');

      final ops = (await db.pendingOutbox()).map((e) => e.operation).toList();
      expect(ops, contains('customer.create'));
    });
  });

}
