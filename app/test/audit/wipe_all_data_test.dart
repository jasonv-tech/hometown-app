import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('wipeAllData clears FK-linked rows without throwing', () async {
    final now = DateTime.now();

    final customerId = await db
        .into(db.customers)
        .insert(
          CustomersCompanion.insert(
            ownerUserId: 'owner',
            firstName: 'Ada',
            createdAt: now,
            updatedAt: now,
          ),
        );
    final jobId = await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            ownerUserId: 'owner',
            customerId: Value(customerId),
            status: JobStatus.scheduled,
            serviceTitle: 'Pool clean',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.invoices)
        .insert(
          InvoicesCompanion.insert(
            ownerUserId: 'owner',
            jobId: Value(jobId),
            customerId: Value(customerId),
            status: InvoiceStatus.draft,
            createdAt: now,
            updatedAt: now,
          ),
        );
    final threadId = await db
        .into(db.chatThreads)
        .insert(
          ChatThreadsCompanion.insert(
            ownerUserId: 'owner',
            customerId: Value(customerId),
            sourceType: ThreadSource.manual,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            threadId: threadId,
            role: MessageRole.user,
            content: 'hi',
            createdAt: now,
          ),
        );

    final fkRows = await db
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(fkRows.data.values.first, 1);

    await expectLater(db.wipeAllData(), completes);

    for (final table in db.allTables) {
      final rows = await db.select(table).get();
      expect(rows, isEmpty, reason: table.actualTableName);
    }
  });
}
