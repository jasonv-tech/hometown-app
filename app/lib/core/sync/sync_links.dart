import 'package:hometown_workforce/core/db/database.dart';

/// The ids an estimate or invoice uses to say which job and customer it
/// belongs to, both ways across the sync.
///
/// The outbox bodies always had room for `job_client_id`, and the server
/// stores and returns it, but no repository ever filled it in: on 9-oct none
/// of the 31 invoices and 32 estimates on the server knew their job. The link
/// lived on the phone that made it, so on another phone, or after a reinstall,
/// a job's invoices and estimates were nowhere on its page.
abstract final class SyncLinks {
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// The server rejects anything that is not a UUID, and with it the whole
  /// row: three jobs there have an empty id. Better no link than no invoice.
  static String? uuidOrNull(String? id) =>
      id != null && _uuid.hasMatch(id) ? id : null;

  static Future<String?> jobClientId(AppDatabase db, int? jobId) async =>
      jobId == null ? null : uuidOrNull((await db.jobById(jobId))?.remoteId);

  static Future<String?> customerClientId(
    AppDatabase db,
    int? customerId,
  ) async => customerId == null
      ? null
      : uuidOrNull((await db.customerById(customerId))?.remoteId);

  /// The local job a pulled row names, or null when it names none or one this
  /// phone does not have (the row then keeps whatever link it had here).
  static Future<int?> localJobId(AppDatabase db, Object? jobClientId) async =>
      jobClientId is String && jobClientId.isNotEmpty
      ? (await db.jobByRemoteId(jobClientId))?.id
      : null;

  static Future<int?> localCustomerId(
    AppDatabase db,
    Object? customerClientId,
  ) async => customerClientId is String && customerClientId.isNotEmpty
      ? (await db.customerByRemoteId(customerClientId))?.id
      : null;
}
