import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/features/receipts/presentation/widgets/receipt_photo.dart';

void main() {
  late AppDatabase db;
  late Directory tmp;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('receipt_photo_test');
  });

  tearDown(() async {
    await db.close();
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  Future<Receipt> insert({required String photoPath, String? photoUrl}) async {
    final now = DateTime.now();
    final id = await db.receiptsDao.upsertReceipt(
      ReceiptsCompanion.insert(
        ownerUserId: 'owner-1',
        photoPath: photoPath,
        capturedAt: now,
        createdAt: now,
        remoteId: const Value('receipt-uuid'),
        photoUrl: Value(photoUrl),
      ),
    );
    return (await db.receiptsDao.watchReceiptById(id).first)!;
  }

  test('this phone shows its own file, not the network', () async {
    final file = File('${tmp.path}/receipt.jpg')..writeAsBytesSync([1, 2, 3]);
    final receipt = await insert(
      photoPath: file.path,
      photoUrl: 'https://cdn.test/receipt.jpg',
    );

    expect(receiptPhotoProvider(receipt), isA<FileImage>());
  });

  test('a new phone has no file and falls back to the account copy', () async {
    final receipt = await insert(
      photoPath: '',
      photoUrl: 'https://cdn.test/receipt.jpg',
    );

    final image = receiptPhotoProvider(receipt);
    expect(image, isA<NetworkImage>());
    expect((image! as NetworkImage).url, 'https://cdn.test/receipt.jpg');
  });

  test('a deleted local file falls back to the account copy', () async {
    final receipt = await insert(
      photoPath: '${tmp.path}/wiped.jpg',
      photoUrl: 'https://cdn.test/receipt.jpg',
    );

    expect(receiptPhotoProvider(receipt), isA<NetworkImage>());
  });

  test('an old receipt with no copy anywhere reports nothing to show', () async {
    final receipt = await insert(photoPath: '');

    expect(receiptPhotoProvider(receipt), isNull);
  });

  test('receipts pending upload are the ones without an account copy', () async {
    final now = DateTime.now();
    await db.receiptsDao.upsertReceipt(
      ReceiptsCompanion.insert(
        ownerUserId: 'owner-1',
        photoPath: '/a.jpg',
        capturedAt: now,
        createdAt: now,
        remoteId: const Value('pending-1'),
      ),
    );
    await db.receiptsDao.upsertReceipt(
      ReceiptsCompanion.insert(
        ownerUserId: 'owner-1',
        photoPath: '/b.jpg',
        capturedAt: now,
        createdAt: now,
        remoteId: const Value('done-1'),
        photoUrl: const Value('https://cdn.test/b.jpg'),
      ),
    );
    await db.receiptsDao.upsertReceipt(
      ReceiptsCompanion.insert(
        ownerUserId: 'someone-else',
        photoPath: '/c.jpg',
        capturedAt: now,
        createdAt: now,
        remoteId: const Value('theirs-1'),
      ),
    );

    final pending = await db.receiptsDao.receiptsWithoutPhotoUrl('owner-1');

    expect(pending.map((r) => r.remoteId), ['pending-1']);
  });
}
