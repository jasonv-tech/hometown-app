import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';

/// One job in a conversation: a booked appointment, a lead the assistant is
/// still working out, or a manual job for the same customer. [jobId] is the
/// local row when there is one — a backend appointment the device hasn't synced
/// yet has none, so anything editing it must create the row first.
class CustomerJob {
  const CustomerJob({
    required this.serviceTitle,
    required this.status,
    this.priceMin,
    this.priceMax,
    this.priceLabel,
    this.scheduledAt,
    this.address,
    this.notes,
    this.jobId,
    this.appointmentRemoteId,
    this.photoPaths = const [],
  });

  factory CustomerJob.fromRow(Job job) => CustomerJob(
    serviceTitle: job.serviceTitle,
    status: job.status,
    priceMin: job.priceMin,
    priceMax: job.priceMax,
    priceLabel: Fmt.priceRange(job.priceMin, job.priceMax),
    scheduledAt: job.scheduledAt,
    address: job.address,
    notes: job.notes,
    jobId: job.id,
    appointmentRemoteId: job.appointmentRemoteId,
    photoPaths: decodePhotoPaths(job.photoPathsJson),
  );

  final String serviceTitle;
  final JobStatus status;

  /// Numeric price, present once a local row backs the job — what the price
  /// editor needs. A backend-only snapshot carries [priceLabel] instead.
  final double? priceMin;
  final double? priceMax;
  final String? priceLabel;

  final DateTime? scheduledAt;
  final String? address;
  final String? notes;
  final int? jobId;
  final String? appointmentRemoteId;

  /// Hosted URLs, plus any photo still waiting to upload.
  final List<String> photoPaths;

  bool get isClosed =>
      status == JobStatus.completed || status == JobStatus.cancelled;

  /// Still being worked out: no time on the books yet.
  bool get isPending => scheduledAt == null && !isClosed;

  String? get price => priceLabel ?? Fmt.priceRange(priceMin, priceMax);
}

JobStatus _statusFrom(String? raw, {required bool hasTime}) => switch (raw) {
  'pending' => JobStatus.pending,
  'scheduled' => JobStatus.scheduled,
  'in_progress' => JobStatus.inProgress,
  'completed' => JobStatus.completed,
  'estimated' => JobStatus.estimated,
  'cancelled' => JobStatus.cancelled,
  _ => hasTime ? JobStatus.scheduled : JobStatus.pending,
};

/// Every job tied to a conversation: the backend's appointment list (or its
/// single-job snapshot) plus the customer's manual jobs, each resolved to its
/// local row when synced. Soonest active first, finished last — so index 0 is
/// the one a contractor most likely wants to edit.
final customerJobsProvider = Provider.autoDispose
    .family<List<CustomerJob>, ChatThread>((ref, thread) {
      final localJobs = ref.watch(allJobsProvider).value ?? const <Job>[];
      Job? localByAppt(String? apptId) {
        if (apptId == null) return null;
        for (final j in localJobs) {
          if (j.appointmentRemoteId == apptId) return j;
        }
        return null;
      }

      final jobs = <CustomerJob>[];

      final listJson = thread.apptListJson;
      if (listJson != null && listJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(listJson);
          if (decoded is List) {
            for (final raw in decoded) {
              if (raw is! Map) continue;
              final a = raw.cast<String, dynamic>();
              final apptId = '${a['id']}';
              final local = localByAppt(apptId);
              final at = DateTime.tryParse('${a['scheduled_at'] ?? ''}')?.toLocal();
              jobs.add(
                local != null
                    ? CustomerJob.fromRow(local)
                    : CustomerJob(
                        serviceTitle: (a['service_type'] as String?) ?? 'Service',
                        status: a['is_closed'] == true
                            ? JobStatus.completed
                            : _statusFrom(
                                a['status'] as String?,
                                hasTime: at != null,
                              ),
                        priceLabel: a['price_range'] as String?,
                        scheduledAt: at,
                        address: a['address'] as String?,
                        appointmentRemoteId: apptId,
                      ),
              );
            }
          }
        } on Object {
          // Bad JSON → fall through to the single-job snapshot below.
        }
      }

      if (jobs.isEmpty) {
        final job =
            (thread.pinnedJobId == null
                ? null
                : ref.watch(jobByIdProvider(thread.pinnedJobId!)).value) ??
            localByAppt(thread.apptRemoteId);
        if (job != null) {
          jobs.add(CustomerJob.fromRow(job));
        } else if (thread.apptServiceTitle != null) {
          jobs.add(
            CustomerJob(
              serviceTitle: thread.apptServiceTitle!,
              status: _statusFrom(
                thread.appointmentStatus,
                hasTime: thread.appointmentAt != null,
              ),
              priceLabel: thread.apptPriceRange,
              scheduledAt: thread.appointmentAt,
              address: thread.apptAddress,
              appointmentRemoteId: thread.apptRemoteId,
            ),
          );
        }
      }

      // Manual jobs for the same customer ride along, so a conversation shows
      // their whole workload rather than only what the assistant booked.
      if (thread.customerId != null) {
        final covered = jobs.map((j) => j.jobId).whereType<int>().toSet();
        for (final j in localJobs) {
          if (j.customerId != thread.customerId || covered.contains(j.id)) {
            continue;
          }
          if (j.status == JobStatus.completed ||
              j.status == JobStatus.cancelled) {
            continue;
          }
          jobs.add(CustomerJob.fromRow(j));
        }
      }

      jobs.sort((a, b) {
        if (a.isClosed != b.isClosed) return a.isClosed ? 1 : -1;
        final at = a.scheduledAt;
        final bt = b.scheduledAt;
        if (at == null && bt == null) return 0;
        // A job with no time set is the one still being worked out — keep it
        // ahead of the scheduled ones, since it's what needs attention.
        if (at == null) return -1;
        if (bt == null) return 1;
        return at.compareTo(bt);
      });

      return jobs;
    });
