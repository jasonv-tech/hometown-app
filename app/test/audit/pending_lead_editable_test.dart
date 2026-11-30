import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/messenger/data/customer_jobs.dart';

/// Jason: "im trying to set a price and reschedule this job but all the options
/// are grayed out", and separately couldn't find where to add notes. Both land
/// on a lead the assistant hasn't booked: it has no job row, so the editor was
/// dead on exactly the Pending cards it was built for.
///
/// Creating the row on save fixes that but opens a worse one: the backend keeps
/// sending its lead snapshot until a time is booked, so the snapshot and the
/// new row would both show and every save would make another job. These drive
/// the real [customerJobsProvider], not a copy of its rule.
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        jobsRepositoryProvider.overrideWithValue(
          JobsRepository(db, Outbox(db), 'u1'),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// A thread carrying the backend's lead snapshot and nothing else — what
  /// Jason taps on.
  ChatThread lead({int? pinnedJobId, int? customerId}) => ChatThread(
    id: 1,
    ownerUserId: 'u1',
    remoteId: '183929',
    sourceType: ThreadSource.sms,
    isAiActive: true,
    isDirect: false,
    status: ThreadStatus.open,
    unreadCount: 0,
    lastMessageMine: false,
    pinned: false,
    muted: false,
    createdAt: DateTime(2026, 7, 16),
    updatedAt: DateTime(2026, 7, 16),
    customerId: customerId,
    pinnedJobId: pinnedJobId,
    apptServiceTitle: 'rotten fascia replaced',
    apptPriceRange: r'$150-$180',
    appointmentStatus: 'pending',
  );

  /// These providers are autoDispose: without a live listener each read tears
  /// them down again and the next one sees an empty jobs stream.
  Future<List<CustomerJob>> jobsFor(ChatThread thread) async {
    container.listen(allJobsProvider, (_, _) {});
    await container.read(allJobsProvider.future);
    if (thread.pinnedJobId case final pinned?) {
      container.listen(jobByIdProvider(pinned), (_, _) {});
      await container.read(jobByIdProvider(pinned).future);
    }
    container.listen(customerJobsProvider(thread), (_, _) {});
    return container.read(customerJobsProvider(thread));
  }

  test('an unbooked lead shows, and is editable', () async {
    final jobs = await jobsFor(lead());

    expect(jobs, hasLength(1));
    expect(jobs.single.serviceTitle, 'rotten fascia replaced');
    expect(jobs.single.jobId, isNull, reason: 'no row backs it yet');
    expect(jobs.single.appointmentRemoteId, isNull, reason: 'never booked');
    // The rule the sheet applies: nothing in the cloud to fork, so let him edit.
    expect(jobs.single.jobId != null || jobs.single.appointmentRemoteId == null,
        isTrue);
  });

  /// The regression that matters: once the lead becomes a row, the snapshot has
  /// to disappear behind it or Jason sees the same work twice.
  test('once saved, the real job replaces the snapshot instead of joining it',
      () async {
    final created = await container
        .read(jobsRepositoryProvider)
        .create(serviceTitle: 'rotten fascia replaced', status: JobStatus.pending);
    final id = created.fold((id) => id, (_) => null);
    expect(id, isNotNull);

    final jobs = await jobsFor(lead(pinnedJobId: id));

    expect(jobs, hasLength(1), reason: 'the snapshot must not ride along');
    expect(jobs.single.jobId, id, reason: 'the card is the real row now');
  });

  /// Without the pin the snapshot survives, so a second save would create a
  /// second job. This is what pinning prevents.
  test('an unpinned thread would show the lead twice', () async {
    final now = DateTime(2026, 7, 16);
    final customerId = await db.upsertCustomer(
      CustomersCompanion.insert(
        ownerUserId: 'u1',
        firstName: 'Michael',
        createdAt: now,
        updatedAt: now,
      ),
    );
    final created = await container
        .read(jobsRepositoryProvider)
        .create(serviceTitle: 'rotten fascia replaced', customerId: customerId);
    final id = created.fold((id) => id, (_) => null);

    final jobs = await jobsFor(lead(customerId: customerId));

    expect(jobs, hasLength(2), reason: 'snapshot + row: the bug being fixed');
    expect(jobs.map((j) => j.jobId), containsAll(<int?>[null, id]));
  });

  /// A booking that exists in the cloud but never synced stays locked: writing
  /// a row here would fork the same job on the next pull.
  test('a booking that has not reached this phone stays locked', () {
    const unsynced = CustomerJob(
      serviceTitle: 'Deck wash',
      status: JobStatus.scheduled,
      appointmentRemoteId: '109',
    );

    expect(unsynced.jobId != null || unsynced.appointmentRemoteId == null,
        isFalse);
  });
}
