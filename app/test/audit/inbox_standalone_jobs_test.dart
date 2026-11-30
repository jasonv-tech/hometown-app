import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

/// Jason: "the manual jobs I create need to appear as a message card with all
/// the consumer data, so I can see all my jobs in one place." A job he typed in
/// has no conversation, so the inbox never showed it — these lock in which jobs
/// have to surface there and which would be duplicates.
void main() {
  late AppDatabase db;
  late JobsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = JobsRepository(db, Outbox(db), 'u1');
  });

  tearDown(() => db.close());

  /// Mirrors the rule the inbox applies: an open job needs its own row unless
  /// a conversation already carries it — either because it came from a booking
  /// that has a thread, or because its customer is already texting.
  bool needsOwnRow(
    Job job,
    Set<int> customersWithThreads, {
    Set<String> bookedApptIds = const {},
  }) =>
      job.status != JobStatus.completed &&
      job.status != JobStatus.cancelled &&
      (job.appointmentRemoteId == null ||
          !bookedApptIds.contains(job.appointmentRemoteId)) &&
      (job.customerId == null || !customersWithThreads.contains(job.customerId));

  test('a hand-entered job with no conversation gets a row', () async {
    await repo.create(serviceTitle: 'Punch list unit 82');
    final job = (await repo.watchAll().first).single;

    expect(needsOwnRow(job, {}), isTrue);
  });

  test('a job whose customer already texts is not duplicated', () async {
    final now = DateTime.now();
    final customerId = await db.upsertCustomer(
      CustomersCompanion.insert(
        ownerUserId: 'u1',
        firstName: 'Krystof',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await repo.create(serviceTitle: 'Gate repair', customerId: customerId);
    final job = (await repo.watchAll().first).single;

    expect(
      needsOwnRow(job, {customerId}),
      isFalse,
      reason: 'it already rides along in that conversation',
    );
    expect(
      needsOwnRow(job, {999}),
      isTrue,
      reason: 'a different customer having a thread is irrelevant',
    );
  });

  /// The assistant's bookings now arrive with a job row so they can be edited.
  /// That job belongs to a conversation which is already in the inbox — listing
  /// it again shows the same work twice, the second time with no name on it.
  test('a job the assistant booked rides in its conversation, not twice', () async {
    await repo.create(serviceTitle: 'Deck pressure wash + reseal');
    final row = (await repo.watchAll().first).single;
    final job = row.copyWith(appointmentRemoteId: const Value('109'));

    expect(
      needsOwnRow(job, {}, bookedApptIds: {'109'}),
      isFalse,
      reason: 'its conversation already shows this job',
    );
    expect(
      needsOwnRow(job, {}, bookedApptIds: {'999'}),
      isTrue,
      reason: 'no conversation covers this booking, so it needs a row',
    );
  });

  test('finished jobs stay out of the inbox', () async {
    await repo.create(serviceTitle: 'Old job');
    final job = (await repo.watchAll().first).single;

    for (final status in [JobStatus.completed, JobStatus.cancelled]) {
      expect(needsOwnRow(job.copyWith(status: status), {}), isFalse);
    }
    for (final status in [
      JobStatus.pending,
      JobStatus.estimated,
      JobStatus.scheduled,
      JobStatus.inProgress,
    ]) {
      expect(needsOwnRow(job.copyWith(status: status), {}), isTrue);
    }
  });
}
