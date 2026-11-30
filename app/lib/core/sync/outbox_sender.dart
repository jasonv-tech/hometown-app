import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/sync/outbox_bodies.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';

/// Translates a single outbox entry into its HTTP call. Each request carries
/// the entry's stable `Idempotency-Key` so a retry never double-applies on the
/// server. Resource ids are the device-local `client_id` (a uuid the server
/// reconciles against).
///
/// Operations requiring a binary upload (post photos, verification ID photos,
/// the AI photo estimate) are NOT drained here — they upload inline while
/// online. This sender only carries JSON.
class OutboxSender {
  OutboxSender(this._dio);
  final Dio _dio;

  /// Sends [entry]. Returns normally on success; throws [DioException] on
  /// failure so the coordinator can record the attempt + retry later.
  Future<void> send(OutboxEntry entry) async {
    final op = SyncOperation.fromWire(entry.operation);
    if (op == null) return; // Unknown op: drop silently (forward-compat).

    final payload = jsonDecode(entry.payloadJson) as Map<String, dynamic>;
    final options = Options(headers: {'Idempotency-Key': entry.idempotencyKey});

    switch (op) {
      // --- Customers ---
      case SyncOperation.customerCreate:
        await _dio.post<void>(
          ApiEndpoints.customers,
          data: OutboxBodies.customer(payload),
          options: options,
        );
      case SyncOperation.customerUpdate:
        await _dio.patch<void>(
          '${ApiEndpoints.customers}/${payload['client_id']}',
          data: OutboxBodies.customer(payload),
          options: options,
        );
      case SyncOperation.customerDelete:
        await _dio.delete<void>(
          '${ApiEndpoints.customers}/${payload['client_id']}',
          data: {'updated_at_ms': payload['updated_at_ms']},
          options: options,
        );

      // --- Jobs ---
      case SyncOperation.jobCreate:
        await _dio.post<void>(
          ApiEndpoints.jobs,
          data: OutboxBodies.job(payload),
          options: options,
        );
      case SyncOperation.jobUpdate:
        await _dio.patch<void>(
          '${ApiEndpoints.jobs}/${payload['client_id']}',
          data: OutboxBodies.job(payload),
          options: options,
        );
      case SyncOperation.jobDelete:
        await _dio.delete<void>(
          '${ApiEndpoints.jobs}/${payload['client_id']}',
          data: {'updated_at_ms': payload['updated_at_ms']},
          options: options,
        );

      // --- Estimates (sync to /api/quotes) ---
      case SyncOperation.estimateCreate:
        await _dio.post<void>(
          ApiEndpoints.quotes,
          data: OutboxBodies.estimate(payload),
          options: options,
        );
      case SyncOperation.estimateUpdate:
        await _dio.patch<void>(
          ApiEndpoints.quote('${payload['client_id']}'),
          data: OutboxBodies.estimate(payload),
          options: options,
        );
      case SyncOperation.estimateSend:
        await _dio.post<void>(
          ApiEndpoints.quoteSend('${payload['client_id']}'),
          options: options,
        );
      case SyncOperation.estimateDelete:
        await _dio.delete<void>(
          ApiEndpoints.quote('${payload['client_id']}'),
          options: options,
        );

      // --- Invoices ---
      case SyncOperation.invoiceCreate:
        await _dio.post<void>(
          ApiEndpoints.invoices,
          data: OutboxBodies.invoice(payload),
          options: options,
        );
      case SyncOperation.invoiceUpdate:
        await _dio.patch<void>(
          ApiEndpoints.invoice('${payload['client_id']}'),
          data: OutboxBodies.invoice(payload),
          options: options,
        );
      case SyncOperation.invoiceSend:
        await _dio.post<void>(
          ApiEndpoints.invoiceSend('${payload['client_id']}'),
          options: options,
        );
      case SyncOperation.invoiceDelete:
        await _dio.delete<void>(
          ApiEndpoints.invoice('${payload['client_id']}'),
          options: options,
        );

      // --- Receipts (metadata only; photo stays on-device) ---
      case SyncOperation.receiptCreate:
        await _dio.post<void>(
          ApiEndpoints.receiptsMeta,
          data: OutboxBodies.receipt(payload),
          options: options,
        );
      case SyncOperation.receiptUpdate:
        await _dio.patch<void>(
          '${ApiEndpoints.receiptsMeta}/${payload['client_id']}',
          data: OutboxBodies.receipt(payload),
          options: options,
        );
      case SyncOperation.receiptDelete:
        await _dio.delete<void>(
          '${ApiEndpoints.receiptsMeta}/${payload['client_id']}',
          options: options,
        );

      // --- Mileage ---
      case SyncOperation.mileageCreate:
        await _dio.post<void>(
          ApiEndpoints.mileageMeta,
          data: OutboxBodies.mileage(payload),
          options: options,
        );
      case SyncOperation.mileageUpdate:
        await _dio.patch<void>(
          '${ApiEndpoints.mileageMeta}/${payload['client_id']}',
          data: OutboxBodies.mileage(payload),
          options: options,
        );
      case SyncOperation.mileageDelete:
        await _dio.delete<void>(
          '${ApiEndpoints.mileageMeta}/${payload['client_id']}',
          options: options,
        );

      // --- Chat / messaging ---
      case SyncOperation.messageSend:
        await _dio.post<void>(
          ApiEndpoints.chatMessages('${payload['thread_remote_id']}'),
          data: OutboxBodies.message(payload),
          options: options,
        );
      case SyncOperation.threadCreate:
        await _dio.post<void>(
          ApiEndpoints.chats,
          data: {'customer_id': payload['customer_remote_id']},
          options: options,
        );

      // --- Appointments ---
      case SyncOperation.appointmentCancel:
        await _dio.post<void>(
          ApiEndpoints.appointmentCancel(_appointmentId(payload)),
          options: options,
        );
      case SyncOperation.appointmentReschedule:
        await _dio.post<void>(
          ApiEndpoints.appointmentReschedule(_appointmentId(payload)),
          data: {'starts_at': payload['starts_at']},
          options: options,
        );
      case SyncOperation.appointmentRate:
        await _dio.post<void>(
          ApiEndpoints.appointmentRate(_appointmentId(payload)),
          data: {'rating': payload['rating'], 'review': payload['review']},
          options: options,
        );
      case SyncOperation.appointmentCreate:
      case SyncOperation.appointmentUpdate:
        // Created/updated through the chat AI-booking flow server-side.
        return;

      // --- Social feed ---
      case SyncOperation.postLike:
        await _dio.post<void>(
          ApiEndpoints.socialPostReactions('${payload['post_remote_id']}'),
          data: {'kind': 'like'},
          options: options,
        );
      case SyncOperation.postUnlike:
        await _dio.delete<void>(
          ApiEndpoints.socialPostReaction(
            '${payload['post_remote_id']}',
            'like',
          ),
          options: options,
        );
      case SyncOperation.postComment:
        await _dio.post<void>(
          ApiEndpoints.socialPostComments('${payload['post_remote_id']}'),
          data: OutboxBodies.comment(payload),
          options: options,
        );
      case SyncOperation.postReport:
        await _dio.post<void>(
          ApiEndpoints.moderationReports,
          data: {
            'type': 'post',
            'target_id': payload['post_remote_id'],
            'reason': payload['reason'],
          },
          options: options,
        );
      case SyncOperation.postDelete:
        await _dio.delete<void>(
          ApiEndpoints.socialPost('${payload['post_remote_id']}'),
          options: options,
        );
      case SyncOperation.followCreate:
        await _dio.post<void>(
          ApiEndpoints.socialUserFollow('${payload['user_remote_id']}'),
          options: options,
        );
      case SyncOperation.followDelete:
        await _dio.delete<void>(
          ApiEndpoints.socialUserFollow('${payload['user_remote_id']}'),
          options: options,
        );

      // --- Phone settings ---
      case SyncOperation.phoneSettingsUpdate:
        await _dio.post<void>(
          ApiEndpoints.phoneSettings,
          data: payload,
          options: options,
        );

      case SyncOperation.availabilityUpdate:
        // Idempotent PUT of the whole availability record (singleton).
        await _dio.put<void>(
          ApiEndpoints.contractorAvailability,
          data: payload,
          options: options,
        );

      // Inline-multipart or repo-handled ops: nothing to drain here.
      case SyncOperation.postCreate:
      case SyncOperation.verificationSubmit:
      case SyncOperation.magicLinkCreate:
        return;
    }
  }

  /// Appointment payloads historically used both key spellings.
  String _appointmentId(Map<String, dynamic> payload) =>
      '${payload['appointment_remote_id'] ?? payload['remote_id']}';
}
