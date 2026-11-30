import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/enums.dart';

/// The conversation title becomes the customer's name as soon as the assistant
/// learns it. Anything that dials, copies or searches a number needs the number
/// itself — not the title.
void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<ChatThread> insertThread({
    required String title,
    String? phone,
  }) async {
    final now = DateTime.now();
    final id = await db.upsertThread(
      ChatThreadsCompanion.insert(
        ownerUserId: 'owner-1',
        sourceType: ThreadSource.sms,
        createdAt: now,
        updatedAt: now,
        sourceNumber: Value(title),
        customerPhone: Value(phone),
      ),
    );
    return (await db.watchThreadById(id).first)!;
  }

  test('the number survives the title turning into a name', () async {
    final thread = await insertThread(
      title: 'Alicia Nguyen',
      phone: '+12285550107',
    );

    expect(thread.sourceNumber, 'Alicia Nguyen');
    expect(thread.customerPhone, '+12285550107');
  });

  test('a conversation with no number reports none, not the name', () async {
    final thread = await insertThread(title: 'Alicia Nguyen');

    expect(thread.customerPhone, isNull);
  });
}
