import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:hometown_workforce/core/db/daos/estimates_dao.dart';
import 'package:hometown_workforce/core/db/daos/feed_dao.dart';
import 'package:hometown_workforce/core/db/daos/invoices_dao.dart';
import 'package:hometown_workforce/core/db/daos/mileage_dao.dart';
import 'package:hometown_workforce/core/db/daos/receipts_dao.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/db/tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

/// The app's local relational store (docs/21_data_models). Business data lives
/// here; settings/cache live in Hive. Every write also enqueues an outbox
/// entry so the SyncCoordinator can push it to the cloud when online.
@DriftDatabase(
  tables: [
    Users,
    Customers,
    Jobs,
    ChatThreads,
    ChatMessages,
    Estimates,
    Appointments,
    Invoices,
    Receipts,
    MileageLogs,
    Posts,
    Comments,
    MagicLinks,
    ContractorAvailability,
    OutboxEntries,
  ],
  daos: [EstimatesDao, InvoicesDao, ReceiptsDao, MileageDao, FeedDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test constructor with an injectable executor (in-memory for tests). The
  /// parameter is named `e` to match Drift's generated super constructor.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 20;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Phase D: feed comments table + a per-device "liked" flag on posts.
        await m.createTable(comments);
        await m.addColumn(posts, posts.likedByMe);
        await _createIndexes();
      }
      if (from < 3) {
        // Liveness: message author for alignment + read receipts.
        await m.addColumn(chatMessages, chatMessages.senderUserId);
      }
      if (from < 4) {
        // Rich inbox: last-message preview + appointment metadata on threads.
        await m.addColumn(chatThreads, chatThreads.lastMessagePreview);
        await m.addColumn(chatThreads, chatThreads.lastMessageMine);
        await m.addColumn(chatThreads, chatThreads.appointmentAt);
        await m.addColumn(chatThreads, chatThreads.appointmentStatus);
      }
      if (from < 5) {
        // Live tracking: server appointment id linked to a contractor job.
        await m.addColumn(jobs, jobs.appointmentRemoteId);
      }
      if (from < 6) {
        // Dynamic agenda: cache the contractor's working availability locally.
        await m.createTable(contractorAvailability);
      }
      if (from < 7) {
        // Pro-to-pro direct messages: flag DM threads so they hide AI controls.
        await m.addColumn(chatThreads, chatThreads.isDirect);
      }
      if (from < 8) {
        // Professional invoices/receipts/mileage: line items, tax/discount,
        // notes, due date; receipt category; mileage trip purpose.
        await m.addColumn(invoices, invoices.itemsJson);
        await m.addColumn(invoices, invoices.taxRate);
        await m.addColumn(invoices, invoices.discountCents);
        await m.addColumn(invoices, invoices.notes);
        await m.addColumn(invoices, invoices.dueAt);
        await m.addColumn(receipts, receipts.category);
        await m.addColumn(receipts, receipts.notes);
        await m.addColumn(mileageLogs, mileageLogs.purpose);
      }
      if (from < 9) {
        await m.addColumn(posts, posts.authorName);
      }
      if (from < 10) {
        // Social video: per-post video media (url/thumbnail/processing).
        await m.addColumn(posts, posts.videoJson);
      }
      if (from < 11) {
        // Messenger job card for SMS threads: appointment snapshot columns so
        // the rich card renders without a linked local Job row.
        await m.addColumn(chatThreads, chatThreads.apptServiceTitle);
        await m.addColumn(chatThreads, chatThreads.apptPriceRange);
        await m.addColumn(chatThreads, chatThreads.apptCustomerName);
      }
      if (from < 12) {
        // Service address snapshot so the in-chat pinned context (and its map)
        // renders for SMS threads without a local Job row.
        await m.addColumn(chatThreads, chatThreads.apptAddress);
      }
      if (from < 13) {
        // Inbox pin/mute (device-local messenger affordances).
        await m.addColumn(chatThreads, chatThreads.pinned);
        await m.addColumn(chatThreads, chatThreads.muted);
      }
      if (from < 14) {
        // Per-surface inbox: keep contractor vs client chats separate.
        await m.addColumn(chatThreads, chatThreads.surface);
      }
      if (from < 15) {
        // Multi-appointment carousel: cache the customer's active appointments
        // list (JSON) so the chat can show a swipeable card per job.
        await m.addColumn(chatThreads, chatThreads.apptListJson);
      }
      if (from < 16) {
        // Server appointment id snapshot: lets a single-appointment thread
        // resolve its synced local Job so the card opens the editable form.
        await m.addColumn(chatThreads, chatThreads.apptRemoteId);
      }
      if (from < 17) {
        // Receipt photos reach the account now, so a new phone can still show
        // the proof behind a deduction.
        await m.addColumn(receipts, receipts.photoUrl);
      }
      if (from < 18) {
        // The customer's real number: sourceNumber holds the display title,
        // which became their name, so Call had nothing to dial.
        await m.addColumn(chatThreads, chatThreads.customerPhone);
      }
      if (from < 19) {
        // Punch lists: a job's check-off tasks, stored inline as JSON.
        await m.addColumn(jobs, jobs.tasksJson);
      }
      if (from < 20) {
        // Private lines to the assistant, which the customer never sees.
        await m.addColumn(chatMessages, chatMessages.isInternal);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_messages_thread '
      'ON chat_messages (thread_id, created_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_jobs_owner_status '
      'ON jobs (owner_user_id, status, scheduled_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_customers_owner '
      'ON customers (owner_user_id, last_name, first_name)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_outbox_status '
      'ON outbox_entries (status, created_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_estimates_owner '
      'ON estimates (owner_user_id, created_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_invoices_owner '
      'ON invoices (owner_user_id, created_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_receipts_owner '
      'ON receipts (owner_user_id, captured_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_mileage_owner '
      'ON mileage_logs (owner_user_id, started_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_posts_created '
      'ON posts (status, created_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_comments_post '
      'ON comments (post_remote_id, created_at)',
    );
  }

  // --- Jobs ---
  Stream<List<Job>> watchJobs(String ownerUserId) =>
      (select(jobs)
            ..where((j) => j.ownerUserId.equals(ownerUserId))
            ..orderBy([
              (j) => OrderingTerm(
                expression: j.scheduledAt,
              ),
            ]))
          .watch();

  Stream<List<Job>> watchUpcomingJobs(String ownerUserId, {int limit = 20}) =>
      (select(jobs)
            ..where(
              (j) =>
                  j.ownerUserId.equals(ownerUserId) &
                  j.status.isNotIn([
                    JobStatus.completed.name,
                    JobStatus.cancelled.name,
                  ]),
            )
            ..orderBy([(j) => OrderingTerm.asc(j.scheduledAt)])
            ..limit(limit))
          .watch();

  /// Every job the calendar has to draw.
  ///
  /// Deliberately not [watchUpcomingJobs]: that one hides completed work for
  /// the dashboard's "what's left today" card and caps at 20 rows. The
  /// calendar needs the opposite — completed jobs are what the grey blocks
  /// are, and a busy month runs well past twenty. Cancelled work is the only
  /// thing left out, because it no longer holds its hour.
  Stream<List<Job>> watchScheduleJobs(String ownerUserId) =>
      (select(jobs)
            ..where(
              (j) =>
                  j.ownerUserId.equals(ownerUserId) &
                  j.status.isNotValue(JobStatus.cancelled.name),
            )
            ..orderBy([(j) => OrderingTerm.asc(j.scheduledAt)]))
          .watch();

  Future<int> countJobs(String ownerUserId) async {
    final count = jobs.id.count();
    final query = selectOnly(jobs)
      ..addColumns([count])
      ..where(jobs.ownerUserId.equals(ownerUserId));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<int> upsertJob(JobsCompanion entry) =>
      into(jobs).insertOnConflictUpdate(entry);

  Future<void> deleteJob(int id) =>
      (delete(jobs)..where((j) => j.id.equals(id))).go();

  Stream<Job?> watchJobById(int id) =>
      (select(jobs)..where((j) => j.id.equals(id))).watchSingleOrNull();

  Future<Job?> jobById(int id) =>
      (select(jobs)..where((j) => j.id.equals(id))).getSingleOrNull();

  /// Jobs carrying photos, for the uploader to sift. A row can mix hosted URLs
  /// with paths still pending upload, so which ones are pending is decided in
  /// Dart rather than with a LIKE that would skip the mixed rows.
  Future<List<Job>> jobsWithPhotos(String ownerUserId) =>
      (select(jobs)..where(
            (j) =>
                j.ownerUserId.equals(ownerUserId) &
                j.photoPathsJson.isNotNull(),
          ))
          .get();

  /// Jobs carrying a punch list, for the task-photo uploader to sift. As with
  /// [jobsWithPhotos], which task photos are still local is decided in Dart.
  Future<List<Job>> jobsWithTasks(String ownerUserId) =>
      (select(jobs)..where(
            (j) => j.ownerUserId.equals(ownerUserId) & j.tasksJson.isNotNull(),
          ))
          .get();

  Stream<List<Job>> watchJobsByCustomer(int customerId) =>
      (select(jobs)
            ..where((j) => j.customerId.equals(customerId))
            ..orderBy([(j) => OrderingTerm.desc(j.createdAt)]))
          .watch();

  // --- Customers ---
  Stream<List<Customer>> watchCustomers(String ownerUserId) =>
      (select(customers)
            ..where((c) => c.ownerUserId.equals(ownerUserId))
            ..orderBy([(c) => OrderingTerm.asc(c.firstName)]))
          .watch();

  Future<int> upsertCustomer(CustomersCompanion entry) =>
      into(customers).insertOnConflictUpdate(entry);

  Future<void> deleteCustomer(int id) =>
      (delete(customers)..where((c) => c.id.equals(id))).go();

  Stream<Customer?> watchCustomerById(int id) =>
      (select(customers)..where((c) => c.id.equals(id))).watchSingleOrNull();

  // --- Cloud pull lookups (by stable client id stored in remoteId) ---
  Future<Job?> jobByRemoteId(String remoteId) => (select(
    jobs,
  )..where((j) => j.remoteId.equals(remoteId))).getSingleOrNull();

  Future<Customer?> customerById(int id) =>
      (select(customers)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<Customer?> customerByRemoteId(String remoteId) => (select(
    customers,
  )..where((c) => c.remoteId.equals(remoteId))).getSingleOrNull();

  /// Match a customer by phone regardless of formatting (last 10 digits),
  /// so an SMS thread can link to the device-CRM customer it belongs to.
  Future<Customer?> customerByPhoneDigits(
    String ownerUserId,
    String phone,
  ) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return null;
    final tail = digits.substring(digits.length - 10);
    final rows =
        await (select(
              customers,
            )..where(
              (c) => c.ownerUserId.equals(ownerUserId) & c.phone.isNotNull(),
            ))
            .get();
    for (final c in rows) {
      final d = (c.phone ?? '').replaceAll(RegExp(r'\D'), '');
      if (d.length >= 10 && d.substring(d.length - 10) == tail) return c;
    }
    return null;
  }

  /// Delete a server-deleted job without tripping the FK pragma: detach the
  /// nullable children, drop the appointments that require a job, then the row.
  Future<void> deleteJobByRemoteId(String remoteId) async {
    final job = await jobByRemoteId(remoteId);
    if (job == null) return;
    await transaction(() async {
      await (delete(appointments)..where((a) => a.jobId.equals(job.id))).go();
      await (update(estimates)..where((e) => e.jobId.equals(job.id))).write(
        const EstimatesCompanion(jobId: Value(null)),
      );
      await (update(invoices)..where((i) => i.jobId.equals(job.id))).write(
        const InvoicesCompanion(jobId: Value(null)),
      );
      await (update(receipts)..where((r) => r.jobId.equals(job.id))).write(
        const ReceiptsCompanion(jobId: Value(null)),
      );
      await (update(mileageLogs)..where((m) => m.jobId.equals(job.id))).write(
        const MileageLogsCompanion(jobId: Value(null)),
      );
      await (update(posts)..where((p) => p.jobId.equals(job.id))).write(
        const PostsCompanion(jobId: Value(null)),
      );
      await (delete(jobs)..where((j) => j.id.equals(job.id))).go();
    });
  }

  /// Delete a server-deleted customer, detaching every referencing child so
  /// the FK pragma never aborts the pull (children only vanish when the server
  /// deletes them explicitly).
  Future<void> deleteCustomerByRemoteId(String remoteId) async {
    final customer = await customerByRemoteId(remoteId);
    if (customer == null) return;
    await transaction(() async {
      await (update(jobs)..where((j) => j.customerId.equals(customer.id)))
          .write(const JobsCompanion(customerId: Value(null)));
      await (update(estimates)..where((e) => e.customerId.equals(customer.id)))
          .write(const EstimatesCompanion(customerId: Value(null)));
      await (update(invoices)..where((i) => i.customerId.equals(customer.id)))
          .write(const InvoicesCompanion(customerId: Value(null)));
      await (update(chatThreads)
            ..where((t) => t.customerId.equals(customer.id)))
          .write(const ChatThreadsCompanion(customerId: Value(null)));
      await (update(magicLinks)..where((m) => m.customerId.equals(customer.id)))
          .write(const MagicLinksCompanion(customerId: Value(null)));
      await (delete(customers)..where((c) => c.id.equals(customer.id))).go();
    });
  }

  // --- Owner reassignment (anonymous -> signed-in account, docs/06 Rule 4) ---

  /// Re-scope every anonymous row from [fromOwner] to [toOwner] so the user
  /// keeps everything they created before signing up — all owner-scoped
  /// tables, not just jobs/customers. Returns the rows the caller enqueues
  /// for cloud sync.
  Future<
    ({
      List<Job> jobs,
      List<Customer> customers,
      List<Estimate> estimates,
      List<Invoice> invoices,
      ContractorAvailabilityData? availability,
    })
  >
  reassignOwner(String fromOwner, String toOwner) async {
    final movedJobs = await (select(
      jobs,
    )..where((j) => j.ownerUserId.equals(fromOwner))).get();
    final movedCustomers = await (select(
      customers,
    )..where((c) => c.ownerUserId.equals(fromOwner))).get();
    final movedEstimates = await (select(
      estimates,
    )..where((e) => e.ownerUserId.equals(fromOwner))).get();
    final movedInvoices = await (select(
      invoices,
    )..where((i) => i.ownerUserId.equals(fromOwner))).get();
    final movedAvailability = await availabilityByOwner(fromOwner);

    var availabilityKept = movedAvailability != null;

    await transaction(() async {
      // The account may already have its own row (ownerUserId is UNIQUE):
      // keep the anonymous one only when the account has none.
      if (movedAvailability != null) {
        if (await availabilityByOwner(toOwner) == null) {
          await (update(
            contractorAvailability,
          )..where((a) => a.id.equals(movedAvailability.id))).write(
            ContractorAvailabilityCompanion(
              ownerUserId: Value(toOwner),
            ),
          );
        } else {
          await (delete(
            contractorAvailability,
          )..where((a) => a.id.equals(movedAvailability.id))).go();
          availabilityKept = false;
        }
      }
      await (update(jobs)..where((j) => j.ownerUserId.equals(fromOwner))).write(
        JobsCompanion(ownerUserId: Value(toOwner)),
      );
      await (update(customers)..where((c) => c.ownerUserId.equals(fromOwner)))
          .write(CustomersCompanion(ownerUserId: Value(toOwner)));
      await (update(estimates)..where((e) => e.ownerUserId.equals(fromOwner)))
          .write(EstimatesCompanion(ownerUserId: Value(toOwner)));
      await (update(invoices)..where((i) => i.ownerUserId.equals(fromOwner)))
          .write(InvoicesCompanion(ownerUserId: Value(toOwner)));
      await (update(receipts)..where((r) => r.ownerUserId.equals(fromOwner)))
          .write(ReceiptsCompanion(ownerUserId: Value(toOwner)));
      await (update(mileageLogs)..where((m) => m.ownerUserId.equals(fromOwner)))
          .write(MileageLogsCompanion(ownerUserId: Value(toOwner)));
      await (update(posts)..where((p) => p.ownerUserId.equals(fromOwner)))
          .write(PostsCompanion(ownerUserId: Value(toOwner)));
      await (update(chatThreads)..where((t) => t.ownerUserId.equals(fromOwner)))
          .write(ChatThreadsCompanion(ownerUserId: Value(toOwner)));
    });

    return (
      jobs: movedJobs,
      customers: movedCustomers,
      estimates: movedEstimates,
      invoices: movedInvoices,
      availability: availabilityKept ? movedAvailability : null,
    );
  }

  /// Delete every row in every table. Used when the user deletes their
  /// account: store policy expects local personal data to go with it.
  Future<void> wipeAllData() => transaction(() async {
    for (final table in allTables.toList().reversed) {
      await delete(table).go();
    }
  });

  // --- Chat ---
  /// Threads for the inbox. When [surface] is given (a signed-in user with an
  /// active profile), the inbox mirrors the BACKEND: only threads of that
  /// surface that actually came from the server (have a remoteId). Local-only
  /// rows (no remoteId — stale QA seeds or a thread mid-first-sync) are NOT
  /// shown; with an account the server is the source of truth, never local
  /// data. When [surface] is null (signed-out / offline-first), show all of the
  /// owner's open threads.
  Stream<List<ChatThread>> watchThreads(
    String ownerUserId, {
    String? surface,
  }) =>
      (select(chatThreads)
            ..where(
              (t) {
                // NOTE: do NOT filter by status here. Both open AND archived
                // threads must reach the UI, which splits them per filter
                // (the "Archived" tab shows status==archived). Filtering to
                // open here made the Archived tab always empty — an archived
                // chat vanished from every view.
                final base = t.ownerUserId.equals(ownerUserId);
                if (surface == null) return base;
                return base &
                    t.surface.equals(surface) &
                    t.remoteId.isNotNull();
              },
            )
            // Pinned threads first (like a real messenger), then most-recent.
            ..orderBy([
              (t) => OrderingTerm.desc(t.pinned),
              (t) => OrderingTerm.desc(t.lastMessageAt),
            ]))
          .watch();

  /// Drop locally-written bubbles (no remoteId) whose content the server has
  /// echoed back, so a refresh doesn't duplicate the user's own messages.
  Future<void> pruneEchoedLocalMessages(
    int threadId,
    Set<String> serverContents,
  ) async {
    final locals = await (select(
      chatMessages,
    )..where((m) => m.threadId.equals(threadId) & m.remoteId.isNull())).get();
    for (final row in locals) {
      if (serverContents.contains(row.content.trim())) {
        await (delete(chatMessages)..where((m) => m.id.equals(row.id))).go();
      }
    }
  }

  Stream<List<ChatMessage>> watchMessages(int threadId) =>
      (select(chatMessages)
            ..where((m) => m.threadId.equals(threadId))
            ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
          .watch();

  Stream<ChatThread?> watchThreadById(int id) =>
      (select(chatThreads)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<int> upsertThread(ChatThreadsCompanion entry) =>
      into(chatThreads).insertOnConflictUpdate(entry);

  Future<int> upsertMessage(ChatMessagesCompanion entry) =>
      into(chatMessages).insertOnConflictUpdate(entry);

  /// Remove a single local message row (e.g. roll back an optimistic image
  /// bubble whose upload failed, so it never hangs as "sending"). No-op for null.
  Future<void> deleteMessage(int? id) async {
    if (id == null) return;
    await (delete(chatMessages)..where((m) => m.id.equals(id))).go();
  }

  /// Reconcile server deletions: remove this owner's SYNCED threads (those with
  /// a non-null remoteId) whose remoteId is not in [keepRemoteIds], along with
  /// their messages. Local-only threads (remoteId null, not yet synced) are
  /// always kept. Skips the purge entirely when the server returned nothing, so
  /// a transient empty response never wipes the inbox.
  /// When [surface] is given, only reconcile that surface's threads, so a
  /// refresh of one profile's inbox never deletes the other's.
  Future<void> deleteSyncedThreadsNotIn(
    String ownerUserId,
    Set<String> keepRemoteIds, {
    String? surface,
  }) async {
    if (keepRemoteIds.isEmpty) return;
    final stale =
        await (select(chatThreads)..where(
              (t) => t.ownerUserId.equals(ownerUserId) & t.remoteId.isNotNull(),
            ))
            .get();
    final toDelete = stale
        .where(
          (t) =>
              t.remoteId != null &&
              !keepRemoteIds.contains(t.remoteId) &&
              (surface == null || t.surface == surface),
        )
        .map((t) => t.id)
        .toList();
    if (toDelete.isEmpty) return;
    await transaction(() async {
      await (delete(
        chatMessages,
      )..where((m) => m.threadId.isIn(toDelete))).go();
      await (delete(chatThreads)..where((t) => t.id.isIn(toDelete))).go();
    });
  }

  Future<ChatThread?> threadByRemoteId(String remoteId) => (select(
    chatThreads,
  )..where((t) => t.remoteId.equals(remoteId))).getSingleOrNull();

  Future<ChatThread?> threadById(int id) =>
      (select(chatThreads)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The newest text conversation with a customer, by the linked customer or
  /// by the last ten digits of their number (Jason: from a job, one tap to the
  /// texts with that customer).
  Future<ChatThread?> smsThreadWith(
    String ownerUserId, {
    int? customerId,
    String? phone,
  }) async {
    final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
    final last10 = digits.length >= 10
        ? digits.substring(digits.length - 10)
        : null;
    if (customerId == null && last10 == null) return null;
    final rows =
        await (select(chatThreads)
              ..where(
                (t) =>
                    t.ownerUserId.equals(ownerUserId) &
                    t.sourceType.equalsValue(ThreadSource.sms),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.lastMessageAt)]))
            .get();
    for (final t in rows) {
      final theirs = (t.customerPhone ?? '').replaceAll(RegExp(r'\D'), '');
      if ((customerId != null && t.customerId == customerId) ||
          (last10 != null && theirs.endsWith(last10))) {
        return t;
      }
    }
    return null;
  }

  /// The texts about a job (Jason, 21 Nov: the gold button on a job kept
  /// opening a blank "new text" form). The conversation the pro tied to this
  /// job wins, then the one about its booking, then the one with its customer.
  Future<ChatThread?> textsForJob(
    String ownerUserId, {
    int? jobId,
    String? appointmentRemoteId,
    int? customerId,
    String? phone,
  }) async {
    if (jobId != null || appointmentRemoteId != null) {
      final rows =
          await (select(chatThreads)
                ..where(
                  (t) =>
                      t.ownerUserId.equals(ownerUserId) &
                      ((jobId == null
                              ? const Constant(false)
                              : t.pinnedJobId.equals(jobId)) |
                          (appointmentRemoteId == null
                              ? const Constant(false)
                              : t.apptRemoteId.equals(appointmentRemoteId))),
                )
                ..orderBy([(t) => OrderingTerm.desc(t.lastMessageAt)]))
              .get();
      // A text conversation beats an app chat about the same job.
      final texts = rows.where((t) => t.sourceType == ThreadSource.sms);
      final tied = texts.isNotEmpty ? texts.first : rows.firstOrNull;
      if (tied != null) return tied;
    }
    return smsThreadWith(ownerUserId, customerId: customerId, phone: phone);
  }

  /// Every text conversation on the pro's line, newest first.
  Future<List<ChatThread>> smsThreads(String ownerUserId) =>
      (select(chatThreads)
            ..where(
              (t) =>
                  t.ownerUserId.equals(ownerUserId) &
                  t.sourceType.equalsValue(ThreadSource.sms) &
                  (t.surface.isNull() | t.surface.equals('contractor')),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.lastMessageAt)]))
          .get();

  /// Ties a conversation to a customer of the pro's book when nothing ties it
  /// yet, so the customer's "Text" opens it too. The sync keeps it.
  Future<void> linkThreadCustomer(int threadId, int customerId) =>
      (update(chatThreads)
            ..where((t) => t.id.equals(threadId) & t.customerId.isNull()))
          .write(ChatThreadsCompanion(customerId: Value(customerId)));

  /// The user's most recent synced in-app (booking) AI thread, if any. Lets the
  /// search screen reuse one instead of spawning a fresh backend thread on
  /// every open.
  Future<ChatThread?> latestInAppThread(String ownerUserId) =>
      (select(
              chatThreads,
            )
            ..where(
              (t) =>
                  t.ownerUserId.equals(ownerUserId) &
                  t.sourceType.equalsValue(ThreadSource.inApp) &
                  t.remoteId.isNotNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<ChatMessage?> messageByRemoteId(String remoteId) => (select(
    chatMessages,
  )..where((m) => m.remoteId.equals(remoteId))).getSingleOrNull();

  Future<void> markThreadRead(int id) =>
      (update(chatThreads)..where((t) => t.id.equals(id))).write(
        const ChatThreadsCompanion(unreadCount: Value(0)),
      );

  /// Points a conversation at the local job that now backs it. The backend
  /// keeps sending its `pending` snapshot until the assistant books a time, so
  /// without this the snapshot and the real row both show and every save makes
  /// another job.
  Future<void> pinThreadJob(int threadId, int jobId) =>
      (update(chatThreads)..where((t) => t.id.equals(threadId))).write(
        ChatThreadsCompanion(pinnedJobId: Value(jobId)),
      );

  /// Latest local message remote id for a thread (poll cursor).
  Future<int> lastMessageRemoteSeq(int threadId) async {
    final m =
        await (select(chatMessages)
              ..where((m) => m.threadId.equals(threadId))
              ..orderBy([(m) => OrderingTerm.desc(m.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return m?.id ?? 0;
  }

  // --- Outbox ---
  Future<int> enqueueOutbox(OutboxEntriesCompanion entry) =>
      into(outboxEntries).insert(entry);

  /// Drop every queued write. Called on sign-out so a stale queue can never
  /// drain under a different account's token.
  Future<void> clearOutbox() => delete(outboxEntries).go();

  Future<List<OutboxEntry>> pendingOutbox() =>
      (select(outboxEntries)
            ..where((o) => o.status.equalsValue(OutboxStatus.pending))
            ..orderBy([(o) => OrderingTerm.asc(o.createdAt)]))
          .get();

  Stream<int> watchPendingOutboxCount() {
    final count = outboxEntries.id.count();
    final query = selectOnly(outboxEntries)
      ..addColumns([count])
      ..where(outboxEntries.status.equalsValue(OutboxStatus.pending));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  Stream<int> watchFailedOutboxCount() {
    final count = outboxEntries.id.count();
    final query = selectOnly(outboxEntries)
      ..addColumns([count])
      ..where(outboxEntries.status.equalsValue(OutboxStatus.failed));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  /// Requeue every parked entry for a fresh round of attempts (manual retry).
  Future<int> retryFailedOutbox() =>
      (update(
        outboxEntries,
      )..where((o) => o.status.equalsValue(OutboxStatus.failed))).write(
        const OutboxEntriesCompanion(
          status: Value(OutboxStatus.pending),
          attempts: Value(0),
        ),
      );

  Future<void> markOutboxSent(int id) =>
      (update(outboxEntries)..where((o) => o.id.equals(id))).write(
        const OutboxEntriesCompanion(status: Value(OutboxStatus.sent)),
      );

  /// Record a failed delivery attempt: bump the attempt counter + last error,
  /// but keep the entry `pending` so the next pass retries it. The coordinator
  /// parks it via [pruneFailedOutbox] once attempts are exhausted.
  Future<void> markOutboxFailed(int id, String error) async {
    final row = await (select(
      outboxEntries,
    )..where((o) => o.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (update(outboxEntries)..where((o) => o.id.equals(id))).write(
      OutboxEntriesCompanion(
        attempts: Value(row.attempts + 1),
        lastError: Value(error),
        lastAttemptAt: Value(DateTime.now()),
      ),
    );
  }

  /// Park entries that have hit [maxAttempts] as `failed` so the pending queue
  /// can keep draining (the user can retry them from a diagnostics screen).
  Future<int> pruneFailedOutbox(int maxAttempts) =>
      (update(outboxEntries)..where(
            (o) =>
                o.status.equalsValue(OutboxStatus.pending) &
                o.attempts.isBiggerOrEqualValue(maxAttempts),
          ))
          .write(
            const OutboxEntriesCompanion(status: Value(OutboxStatus.failed)),
          );

  // --- Contractor availability (singleton per owner) ---
  Stream<ContractorAvailabilityData?> watchAvailability(String ownerUserId) =>
      (select(
        contractorAvailability,
      )..where((a) => a.ownerUserId.equals(ownerUserId))).watchSingleOrNull();

  Future<ContractorAvailabilityData?> availabilityByOwner(
    String ownerUserId,
  ) => (select(
    contractorAvailability,
  )..where((a) => a.ownerUserId.equals(ownerUserId))).getSingleOrNull();

  /// Upsert the single availability row, keyed by ownerUserId.
  Future<void> upsertAvailability(
    ContractorAvailabilityCompanion entry,
  ) async {
    final existing = await availabilityByOwner(entry.ownerUserId.value);
    if (existing == null) {
      await into(contractorAvailability).insert(entry);
    } else {
      await (update(
        contractorAvailability,
      )..where((a) => a.id.equals(existing.id))).write(entry);
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'hometown_workforce.sqlite'));
    // Open on the main isolate: that's where sqlite3_flutter_libs registers
    // the native library. `createInBackground` spawns an isolate that never
    // sees that registration, so the schema migration silently never runs
    // and every query fails against a 0-byte file (the bug that made the app
    // appear empty on a real device).
    return NativeDatabase(file);
  });
}
