import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/messenger/presentation/new_sms_sheet.dart';

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository(AppDatabase db)
      : super(
          ApiClient(SecureStorageService()),
          db,
          Outbox(db),
          'u1',
          'Alex',
          'en',
        );

  final calls = <({String phone, String message, String? name})>[];

  @override
  Future<Result<int>> createSmsConversation({
    required String phoneE164,
    required String firstMessage,
    String? customerName,
  }) async {
    calls.add((phone: phoneE164, message: firstMessage, name: customerName));
    return const Success(1);
  }
}

Customer _customer(int id, String first, String? last, String phone) =>
    Customer(
      id: id,
      ownerUserId: 'u1',
      firstName: first,
      lastName: last,
      phone: phone,
      smsOptOut: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

final _book = [
  _customer(1, 'Maria', 'Lopez', '5551234567'),
  _customer(2, 'Bob', 'Jones', '(404) 555-0123'),
  _customer(3, 'Marco', 'Diaz', '7705550111'),
];

GoRouter _router() => GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () =>
                      NewSmsSheet.show(context, message: 'Hi there'),
                  child: const Text('open-composer'),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/messages/:id',
          builder: (_, s) =>
              Scaffold(body: Text('thread-${s.pathParameters['id']}')),
        ),
      ],
    );

Future<void> _pumpComposer(
  WidgetTester tester, {
  required List<Override> overrides,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: _router(),
        theme: AppTheme.light(PortalTheme.contractor),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('open-composer'));
  await tester.pumpAndSettle();
}

Finder _toField() => find.byType(TextField).first;

void main() {
  late AppDatabase db;
  late _FakeChatRepository chat;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    chat = _FakeChatRepository(db);
  });

  tearDown(() => db.close());

  List<Override> overrides() => [
        chatRepositoryProvider.overrideWithValue(chat),
        allCustomersProvider.overrideWith((ref) => Stream.value(_book)),
      ];

  testWidgets('typing a name shows matching customer suggestions',
      (tester) async {
    await _pumpComposer(tester, overrides: overrides());

    await tester.enterText(_toField(), 'mar');
    await tester.pump();

    expect(find.text('Maria Lopez'), findsOneWidget);
    expect(find.text('Marco Diaz'), findsOneWidget);
    expect(find.text('Bob Jones'), findsNothing);
  });

  testWidgets('typing digits matches customers by phone', (tester) async {
    await _pumpComposer(tester, overrides: overrides());

    await tester.enterText(_toField(), '40455');
    await tester.pump();

    expect(find.text('Bob Jones'), findsOneWidget);
    expect(find.text('Maria Lopez'), findsNothing);
  });

  testWidgets('tapping a suggestion chips the customer and hides the list',
      (tester) async {
    await _pumpComposer(tester, overrides: overrides());

    await tester.enterText(_toField(), 'maria');
    await tester.pump();
    await tester.tap(find.text('Maria Lopez'));
    await tester.pumpAndSettle();

    expect(find.byType(InputChip), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(InputChip),
        matching: find.text('Maria Lopez'),
      ),
      findsOneWidget,
    );
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('typing 10 valid digits chips the formatted number',
      (tester) async {
    await _pumpComposer(tester, overrides: overrides());

    await tester.enterText(_toField(), '9125550188');
    await tester.pump();

    expect(find.byType(InputChip), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(InputChip),
        matching: find.text('(912) 555-0188'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('removing the chip restores an editable field', (tester) async {
    await _pumpComposer(tester, overrides: overrides());

    await tester.enterText(_toField(), '9125550188');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(InputChip), findsNothing);
    final field = tester.widget<TextField>(_toField());
    expect(field.controller?.text, '9125550188');
  });

  testWidgets('send with a customer chip posts name + phone, no customer id',
      (tester) async {
    await _pumpComposer(tester, overrides: overrides());

    await tester.enterText(_toField(), 'maria');
    await tester.pump();
    await tester.tap(find.text('Maria Lopez'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send text'));
    await tester.pumpAndSettle();

    expect(chat.calls, hasLength(1));
    final call = chat.calls.single;
    expect(call.phone, '+15551234567');
    expect(call.name, 'Maria Lopez');
    expect(call.message, 'Hi there');
    expect(find.text('thread-1'), findsOneWidget);
  });

  testWidgets('send with a raw number posts the E.164 and no name',
      (tester) async {
    await _pumpComposer(tester, overrides: overrides());

    await tester.enterText(_toField(), '9125550188');
    await tester.pump();
    await tester.tap(find.text('Send text'));
    await tester.pumpAndSettle();

    expect(chat.calls, hasLength(1));
    final call = chat.calls.single;
    expect(call.phone, '+19125550188');
    expect(call.name, isNull);
    expect(find.text('thread-1'), findsOneWidget);
  });
}
