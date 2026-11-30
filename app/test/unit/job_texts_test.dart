import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/features/messenger/presentation/open_texts.dart';

/// Jason, 21 Nov: the gold button on a job opened a blank "new text" form
/// instead of the texts with its customer. Replays his case: Marisol Vance
/// saved as 128-555-0112 (copied from the relative who texted for her) while
/// she texted herself from 228-555-0112, and the job's talk was with the
/// relative, 210-555-0191.
void main() {
  const owner = 'u_419';
  late AppDatabase db;
  late Customer marisol;
  late Job job;
  late int relative;
  late int herself;
  final now = DateTime(2026, 11, 21, 10);

  Future<int> thread(String phone, DateTime last, {String? appt}) =>
      db.upsertThread(
        ChatThreadsCompanion.insert(
          ownerUserId: owner,
          sourceType: ThreadSource.sms,
          sourceNumber: Value(phone),
          customerPhone: Value(phone),
          lastMessageAt: Value(last),
          apptRemoteId: Value(appt),
          surface: const Value('contractor'),
          createdAt: last,
          updatedAt: last,
        ),
      );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final customerId = await db
        .into(db.customers)
        .insert(
          CustomersCompanion.insert(
            ownerUserId: owner,
            firstName: 'Marisol',
            lastName: const Value('Vance'),
            phone: const Value('128-555-0112'),
            address: const Value('8447 Rock Glen Rd Biloxi Ms'),
            createdAt: now,
            updatedAt: now,
          ),
        );
    final jobId = await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            ownerUserId: owner,
            customerId: Value(customerId),
            status: JobStatus.scheduled,
            serviceTitle: 'Assemble 14 ft trampoline',
            address: const Value('8447 Rock Glen Rd Biloxi Ms'),
            createdAt: now,
            updatedAt: now,
          ),
        );
    marisol = await (db.select(
      db.customers,
    )..where((c) => c.id.equals(customerId))).getSingle();
    job = await (db.select(
      db.jobs,
    )..where((j) => j.id.equals(jobId))).getSingle();
    relative = await thread('+12105550191', DateTime(2026, 11, 20, 22));
    herself = await thread('+12285550112', DateTime(2026, 11, 21, 10));
  });

  tearDown(() => db.close());

  Future<ChatThread?> textsOfJob() => db.textsForJob(
    owner,
    jobId: job.id,
    appointmentRemoteId: job.appointmentRemoteId,
    customerId: marisol.id,
    phone: marisol.phone,
  );

  test('a mistyped number finds no conversation by itself', () async {
    expect(await textsOfJob(), isNull);
  });

  test('her own number is offered first, the rest stay pickable', () async {
    final all = await db.smsThreads(owner);
    expect(all.map((t) => t.id), [herself, relative]);
    final likely = likelyTexts(all, customer: marisol, job: job);
    expect(likely.map((t) => t.id), [herself]);
  });

  test('the conversation picked once opens from then on', () async {
    await db.pinThreadJob(relative, job.id);
    await db.linkThreadCustomer(relative, marisol.id);
    expect((await textsOfJob())?.id, relative);
    // The customer's own "Text" finds it too.
    expect(
      (await db.smsThreadWith(owner, customerId: marisol.id))?.id,
      relative,
    );
  });

  test('a conversation already tied to someone else keeps them', () async {
    final other = await db
        .into(db.customers)
        .insert(
          CustomersCompanion.insert(
            ownerUserId: owner,
            firstName: 'Kaley',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db.linkThreadCustomer(herself, other);
    await db.linkThreadCustomer(herself, marisol.id);
    final row = await db.threadById(herself);
    expect(row?.customerId, other);
  });

  test('a booked job opens the conversation about its booking', () async {
    final booked = await thread(
      '+16015550100',
      DateTime(2026, 11, 19),
      appt: '174',
    );
    final found = await db.textsForJob(
      owner,
      jobId: job.id,
      appointmentRemoteId: '174',
      customerId: marisol.id,
      phone: marisol.phone,
    );
    expect(found?.id, booked);
  });

  test('an exact number still opens directly', () async {
    final found = await db.textsForJob(
      owner,
      jobId: job.id,
      customerId: marisol.id,
      phone: '(228) 555-0112',
    );
    expect(found?.id, herself);
  });
}
