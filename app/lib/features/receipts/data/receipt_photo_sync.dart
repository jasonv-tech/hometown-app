import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'receipt_photo_sync.g.dart';

/// Backs up receipt photos to the account.
///
/// The numbers on a receipt already synced while the image stayed on the
/// phone, so a new device restored a deduction with no proof behind it. The
/// local file is still what shows day to day — it works offline and costs
/// nothing — and this adds the copy that survives the phone.
class ReceiptPhotoSync {
  ReceiptPhotoSync(this._db, this._client, this._ownerUserId);

  final AppDatabase _db;
  final ApiClient _client;
  final String _ownerUserId;

  /// Uploads the photos of receipts that don't have one in the account yet.
  Future<void> pushAll() async {
    final pending = await _db.receiptsDao.receiptsWithoutPhotoUrl(_ownerUserId);
    for (final receipt in pending) {
      try {
        await push(receipt);
      } on Object catch (e, st) {
        Log.e('receiptPhotoSync id=${receipt.id}', error: e, stackTrace: st);
      }
    }
  }

  Future<void> push(Receipt receipt) async {
    final clientId = receipt.remoteId;
    if (clientId == null || receipt.photoUrl != null) return;
    if (!File(receipt.photoPath).existsSync()) return;

    final form = FormData();
    form.files.add(
      MapEntry('file', await MultipartFile.fromFile(receipt.photoPath)),
    );

    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.receiptPhoto(clientId),
        data: form,
      );
      final url = (res.data?['data'] as Map?)?['url'] as String?;
      if (url == null || url.isEmpty) return;

      await _db.receiptsDao.upsertReceipt(
        receipt.copyWith(photoUrl: Value(url)).toCompanion(true),
      );
    } on DioException catch (e) {
      // A receipt the server hasn't seen yet (404) retries once its outbox
      // entry lands; anything else retries on the next sweep too.
      Log.e('receiptPhotoSync.push failed', error: e);
    }
  }
}

@riverpod
ReceiptPhotoSync receiptPhotoSync(Ref ref) => ReceiptPhotoSync(
      ref.watch(appDatabaseProvider),
      ref.watch(apiClientProvider),
      ref.watch(ownerUserIdProvider),
    );
