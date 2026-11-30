import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'jobs_repository.g.dart';

/// Offline-first jobs store (docs/06 Rule 2 + Rule 4). Every read streams from
/// Drift so the UI is instant; every write lands in Drift first and enqueues an
/// outbox entry, so it works identically whether the user is anonymous,
/// offline, or fully signed in. The cloud is layered on in Phase C.
class JobsRepository {
  JobsRepository(this._db, this._outbox, this._ownerUserId);

  static const _uuid = Uuid();
  final AppDatabase _db;
  final Outbox _outbox;

  /// The owner scope for every row. For anonymous users this is the temporary
  /// `local_<uuid>`; on sign-in it becomes the real account id.
  final String _ownerUserId;

  /// Live stream of every job for this owner, newest schedule first.
  Stream<List<Job>> watchAll() => _db.watchJobs(_ownerUserId);

  /// Live stream of upcoming (not completed/cancelled) jobs for the dashboard.
  Stream<List<Job>> watchUpcoming({int limit = 20}) =>
      _db.watchUpcomingJobs(_ownerUserId, limit: limit);

  /// Everything the calendar draws, completed work included.
  Stream<List<Job>> watchForSchedule() => _db.watchScheduleJobs(_ownerUserId);

  /// Live stream of a single job by local id (for the detail screen).
  Stream<Job?> watchById(int id) => _db.watchJobById(id);

  /// Live stream of jobs linked to a customer.
  Stream<List<Job>> watchByCustomer(int customerId) =>
      _db.watchJobsByCustomer(customerId);

  /// How many jobs this owner has. Drives the anonymous cap card.
  Future<int> count() => _db.countJobs(_ownerUserId);

  /// Whether the anonymous/free job cap has been reached. Never blocks existing
  /// data; the UI shows a contextual "create an account to keep going" card.
  Future<bool> atCap() async => (await count()) >= LocalLimits.maxJobs;

  /// A job's pending/scheduled status follows the presence of a time, both
  /// ways. A time on it is a real appointment, never a pending lead (fixes the
  /// "didn't register as scheduled" bug — a lead given a time read grey
  /// "Pending"). And without a time it is a pending lead, never "Scheduled"
  /// (create() defaults to scheduled, so a dateless job otherwise read
  /// "Scheduled" with no date). Only flips the pending ↔ scheduled pair; other
  /// states (completed, cancelled…) are left alone regardless of the time.
  static JobStatus _statusFor(JobStatus status, DateTime? scheduledAt) {
    if (status == JobStatus.pending && scheduledAt != null) {
      return JobStatus.scheduled;
    }
    if (status == JobStatus.scheduled && scheduledAt == null) {
      return JobStatus.pending;
    }
    return status;
  }

  /// Create a job. Writes to Drift, then enqueues the cloud sync.
  Future<Result<int>> create({
    required String serviceTitle,
    JobStatus status = JobStatus.scheduled,
    String? serviceDescription,
    DateTime? scheduledAt,
    int? durationMinutes,
    String? address,
    double? priceMin,
    double? priceMax,
    String? notes,
    int? customerId,
    List<String> photoPaths = const [],
    Map<String, String> photoKinds = const {},
    List<JobTask> tasks = const [],
  }) async {
    try {
      final now = DateTime.now();
      final clientId = _uuid.v4();
      final effectiveStatus = _statusFor(status, scheduledAt);
      final id = await _db.upsertJob(
        JobsCompanion.insert(
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          status: effectiveStatus,
          serviceTitle: serviceTitle,
          serviceDescription: Value(serviceDescription),
          scheduledAt: Value(scheduledAt),
          durationMinutes: Value(durationMinutes),
          address: Value(address),
          priceMin: Value(priceMin),
          priceMax: Value(priceMax),
          notes: Value(notes),
          customerId: Value(customerId),
          photoPathsJson: Value(
            photoPaths.isEmpty
                ? null
                : encodePhotoEntries([
                    for (final p in photoPaths)
                      JobPhoto(p, kind: photoKinds[p]),
                  ]),
          ),
          tasksJson: Value(encodeTasks(tasks)),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _outbox.enqueue(SyncOperation.jobCreate, {
        'client_id': clientId,
        'customer_client_id': await _customerClientId(customerId),
        'service_title': serviceTitle,
        'status': effectiveStatus.name,
        'service_description': serviceDescription,
        'scheduled_at': scheduledAt?.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'address': address,
        'price_min': priceMin,
        'price_max': priceMax,
        'notes': notes,
        'tasks': [for (final t in tasks) t.toJson()],
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return Success(id);
    } on Object catch (e, st) {
      Log.e('jobs.create failed', error: e, stackTrace: st);
      return const Fail(Failure.storage(message: 'Could not save the job.'));
    }
  }

  /// Update an existing job from a full row. Bumps `updatedAt` for sync.
  Future<Result<Unit>> update(Job job) async {
    try {
      final now = DateTime.now();
      // Setting a time on a pending lead makes it a real appointment; keep the
      // status honest so the card stops reading "Pending" with a booked time.
      final normalized = job.copyWith(
        status: _statusFor(job.status, job.scheduledAt),
      );
      await _db.upsertJob(
        normalized.copyWith(updatedAt: now).toCompanion(true),
      );
      await _outbox.enqueue(SyncOperation.jobUpdate, {
        'client_id': normalized.remoteId,
        'customer_client_id': await _customerClientId(normalized.customerId),
        'service_title': normalized.serviceTitle,
        'status': normalized.status.name,
        'service_description': normalized.serviceDescription,
        'scheduled_at': normalized.scheduledAt?.toUtc().toIso8601String(),
        'duration_minutes': normalized.durationMinutes,
        'completed_at': normalized.completedAt?.toUtc().toIso8601String(),
        'address': normalized.address,
        'price_min': normalized.priceMin,
        'price_max': normalized.priceMax,
        'notes': normalized.notes,
        'tasks': [
          for (final t in decodeTasks(normalized.tasksJson)) t.toJson(),
        ],
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('jobs.update failed', error: e, stackTrace: st);
      return const Fail(Failure.storage(message: 'Could not update the job.'));
    }
  }

  /// The customer's stable client id (remoteId) for sync payloads, so the
  /// job-customer relationship actually reaches the cloud.
  Future<String?> _customerClientId(int? customerId) async {
    if (customerId == null) return null;
    return (await _db.customerById(customerId))?.remoteId;
  }

  /// Mark a job complete. Stamps `completedAt` and enqueues the sync.
  Future<Result<Unit>> markDone(Job job) => update(
    job.copyWith(
      status: JobStatus.completed,
      completedAt: Value(DateTime.now()),
    ),
  );

  /// Delete a job locally and enqueue the cloud delete.
  Future<Result<Unit>> delete(Job job) async {
    try {
      await _db.deleteJob(job.id);
      await _outbox.enqueue(SyncOperation.jobDelete, {
        'client_id': job.remoteId,
        'updated_at_ms': DateTime.now().millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('jobs.delete failed', error: e, stackTrace: st);
      return const Fail(Failure.storage(message: 'Could not delete the job.'));
    }
  }
}

@riverpod
JobsRepository jobsRepository(Ref ref) {
  return JobsRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
  );
}

/// Live upcoming jobs for the contractor dashboard.
///
/// Declared as a manual [StreamProvider] rather than a generated one: the
/// element type [Job] is a Drift-generated data class, and riverpod_generator
/// cannot emit a provider over it (it throws InvalidTypeException). Manual
/// providers sidestep that while keeping the same call sites.
final StreamProvider<List<Job>> upcomingJobsProvider =
    StreamProvider.autoDispose<List<Job>>(
      (ref) => ref.watch(jobsRepositoryProvider).watchUpcoming(),
    );

/// Live jobs for the calendar. Separate from [upcomingJobsProvider] because
/// that one hides completed work and stops at 20 rows — on a calendar those
/// are a missing grey block and a silently truncated month.
final StreamProvider<List<Job>> scheduleJobsProvider =
    StreamProvider.autoDispose<List<Job>>(
      (ref) => ref.watch(jobsRepositoryProvider).watchForSchedule(),
    );

/// Live full job list for the jobs screen. Manual for the same reason as
/// [upcomingJobsProvider].
final StreamProvider<List<Job>> allJobsProvider =
    StreamProvider.autoDispose<List<Job>>(
      (ref) => ref.watch(jobsRepositoryProvider).watchAll(),
    );

/// Live single job by id (detail screen). Manual family StreamProvider.
final jobByIdProvider = StreamProvider.autoDispose.family<Job?, int>(
  (ref, id) => ref.watch(jobsRepositoryProvider).watchById(id),
);

/// Live jobs linked to a customer (customer detail screen).
final jobsByCustomerProvider = StreamProvider.autoDispose
    .family<List<Job>, int>(
      (ref, customerId) =>
          ref.watch(jobsRepositoryProvider).watchByCustomer(customerId),
    );

/// One day in the dashboard week strip: a calendar day and how many jobs fall
/// on it.
class DayLoad {
  const DayLoad({required this.day, required this.count});
  final DateTime day;
  final int count;
}

/// A locally-computed summary of the day for the dashboard focus card. No AI,
/// no network: just what's in Drift. Phase C layers the AI brief on top for
/// signed-in premium users.
class DashboardSummary {
  const DashboardSummary({
    required this.totalCount,
    required this.upcomingCount,
    required this.estimatedTotal,
    required this.todayCount,
    required this.weekByDay,
    this.overdueCount = 0,
    this.pendingCount = 0,
    this.pendingTotal = 0,
  });

  final int totalCount;

  /// Jobs still ahead: open, and dated today or later. Undated leads are not
  /// counted — they are on [pendingCount] instead.
  final int upcomingCount;

  /// Money attached to exactly the jobs [upcomingCount] counts, so the two
  /// numbers standing side by side describe the same set.
  final double estimatedTotal;
  final int todayCount;

  /// Open jobs with no date yet. Jason: "jobs that are still waiting for an
  /// assigned date. This way contractors know, they need to check back on
  /// these periodically." They used to be dropped from this summary entirely —
  /// not upcoming, not late, so invisible on the dashboard, which is the one
  /// screen a contractor checks to decide what needs chasing.
  final int pendingCount;

  /// Money on those same undated jobs, kept apart from [estimatedTotal] so
  /// neither number claims work the other has already counted. Jason asked for
  /// this specifically: "it tells the contractor what revenue they can expect
  /// from the jobs that haven't started."
  final double pendingTotal;

  /// Open jobs whose date has already passed: finished work never closed out,
  /// or a no-show. Counted apart so they stop inflating the pipeline, and
  /// surfaced so they do not simply vanish from the dashboard instead.
  final int overdueCount;

  /// Seven entries (today .. +6 days): job count per day for the week strip.
  final List<DayLoad> weekByDay;

  bool get isEmpty => totalCount == 0;
}

/// Locally-derived dashboard summary stream. Manual provider, same rationale
/// as the job-list providers (depends on a Drift-backed stream).
/// The dashboard's arithmetic, as a pure function so it can be tested without
/// a database — the same reason applyAntiFakeBookingGuard() lives apart from
/// its caller.
///
/// [now] is the clock to reckon against; everything is measured from the start
/// of that day.
DashboardSummary summariseJobs(List<Job> jobs, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  var upcoming = 0;
  var estimated = 0.0;
  var todayCount = 0;
  var overdue = 0;
  var pending = 0;
  var pendingTotal = 0.0;
  final counts = <int>[0, 0, 0, 0, 0, 0, 0];

  for (final j in jobs) {
    if (j.status == JobStatus.completed || j.status == JobStatus.cancelled) {
      continue;
    }
    final at = j.scheduledAt;

    // "Upcoming" has to mean upcoming. Counting by status alone put six jobs
    // from July into Jason's pipeline and had one card read "$1,955 · 6
    // Upcoming jobs" directly above "All clear · No jobs scheduled yet" — the
    // live line below it already went by date.
    if (at != null && at.isBefore(today)) {
      overdue++;
      continue;
    }
    // An undated lead is not on the calendar, so it is neither upcoming nor
    // late. It is pending: waiting on a date, and the thing a contractor has
    // to remember to chase. Counted on its own so it stops being invisible.
    if (at == null) {
      pending++;
      pendingTotal += j.priceMax ?? j.priceMin ?? 0;
      continue;
    }

    upcoming++;
    estimated += j.priceMax ?? j.priceMin ?? 0;

    // UTC midnights are exactly 24h apart, so the delta is immune to DST
    // transitions (local midnights can be 23/25h apart).
    final delta = DateTime.utc(
      at.year,
      at.month,
      at.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    if (delta == 0) todayCount++;
    if (delta >= 0 && delta < 7) counts[delta]++;
  }

  return DashboardSummary(
    totalCount: jobs.length,
    upcomingCount: upcoming,
    estimatedTotal: estimated,
    todayCount: todayCount,
    overdueCount: overdue,
    pendingCount: pending,
    pendingTotal: pendingTotal,
    weekByDay: [
      for (var i = 0; i < 7; i++)
        DayLoad(
          day: today.add(Duration(days: i)),
          count: counts[i],
        ),
    ],
  );
}

/// Locally-derived dashboard summary stream. Manual provider, same rationale
/// as the job-list providers (depends on a Drift-backed stream).
final StreamProvider<DashboardSummary> dashboardSummaryProvider =
    StreamProvider.autoDispose<DashboardSummary>(
      (ref) => ref
          .watch(jobsRepositoryProvider)
          .watchAll()
          .map((jobs) => summariseJobs(jobs, DateTime.now())),
    );
