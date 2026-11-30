import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/l10n/generated/app_localizations.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/theme/app_theme.dart';
import 'package:hometown_workforce/core/theme/portal_theme.dart';
import 'package:hometown_workforce/features/profiles/data/profiles_api.dart';
import 'package:hometown_workforce/features/profiles/presentation/contractor_profile_page.dart';
import 'package:hometown_workforce/features/social/data/blocked_users.dart';
import 'package:hometown_workforce/features/social/data/social_graph_repository.dart';

class _NoTokenStorage extends SecureStorageService {
  @override
  Future<String?> readToken() async => null;
}

class _MemoryBlockedUsers extends BlockedUsers {
  @override
  Set<String> build() => <String>{};

  @override
  Future<void> block(String ownerId) async {
    state = {...state, ownerId};
  }

  @override
  Future<void> unblock(String ownerId) async {
    state = {...state}..remove(ownerId);
  }
}

class _RoutedAdapter implements HttpClientAdapter {
  _RoutedAdapter({this.profile = const {}, this.statusCode = 200});

  final Map<String, dynamic> profile;
  final int statusCode;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = options.path.contains('/portfolio')
        ? {'data': <dynamic>[]}
        : {'data': profile};
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _client(HttpClientAdapter adapter) =>
    ApiClient(_NoTokenStorage())..dio.httpClientAdapter = adapter;

const _profile = ContractorProfile(userId: 'user_9', name: 'Marcus Pro');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    Hive.init(Directory.systemTemp.createTempSync('profiles_trust').path);
    await Hive.openBox<dynamic>(HiveBoxes.settings);
    await Hive.openBox<dynamic>(HiveBoxes.session);
  });

  group('user id format helpers', () {
    test('bareUserId strips the user_ prefix, tolerates bare ids', () {
      expect(bareUserId('user_7'), '7');
      expect(bareUserId('7'), '7');
    });

    test('prefixedUserId yields the feed owner format from either form', () {
      expect(prefixedUserId('7'), 'user_7');
      expect(prefixedUserId('user_7'), 'user_7');
    });
  });

  group('verified badge mapping', () {
    Future<ContractorProfile> mapped(Map<String, dynamic> payload) async {
      final api = ProfilesApi(_client(_RoutedAdapter(profile: payload)));
      final result = await api.profile('user_9');
      return switch (result) {
        Success(:final value) => value,
        Fail(:final failure) => fail('expected success, got $failure'),
      };
    }

    test('is_contractor alone does NOT grant the verified badge', () async {
      final p = await mapped({'display_name': 'Ana', 'is_contractor': true});
      expect(p.verified, isFalse);
    });

    test('verification_status == verified grants the badge', () async {
      final p = await mapped({
        'display_name': 'Ana',
        'is_contractor': true,
        'verification_status': 'verified',
      });
      expect(p.verified, isTrue);
    });

    test('explicit verified flag grants the badge', () async {
      final p = await mapped({'display_name': 'Ana', 'verified': true});
      expect(p.verified, isTrue);
    });

    test('non-verified status does not grant the badge', () async {
      final p = await mapped({
        'display_name': 'Ana',
        'verification_status': 'pending',
      });
      expect(p.verified, isFalse);
    });
  });

  group('contractor profile page trust actions', () {
    Future<(ProviderContainer, GoRouter)> pumpProfile(
      WidgetTester tester, {
      required HttpClientAdapter adapter,
      required List<Map<Object?, Object?>> pushedExtras,
    }) async {
      final container = ProviderContainer(
        overrides: [
          contractorProfileProvider.overrideWith(
            (ref, userId) async => _profile,
          ),
          blockedUsersProvider.overrideWith(_MemoryBlockedUsers.new),
          socialGraphRepositoryProvider.overrideWithValue(
            SocialGraphRepository(_client(adapter)),
          ),
        ],
      );
      addTearDown(container.dispose);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const ContractorProfilePage(userId: 'user_9'),
          ),
          GoRoute(
            path: '/search/results',
            builder: (_, s) {
              pushedExtras.add(
                (s.extra as Map?)?.cast<Object?, Object?>() ?? {},
              );
              return const Scaffold(body: SizedBox());
            },
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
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
      await tester.pumpAndSettle();
      return (container, router);
    }

    testWidgets('block hides locally first and hits the bare-id endpoint',
        (tester) async {
      final adapter = _RoutedAdapter();
      final (container, _) = await pumpProfile(
        tester,
        adapter: adapter,
        pushedExtras: [],
      );

      await tester.tap(find.byTooltip(
        const DefaultMaterialLocalizations().moreButtonTooltip,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Block'));
      await tester.pumpAndSettle();

      expect(container.read(blockedUsersProvider), contains('user_9'));
      final blockCalls =
          adapter.requests.where((r) => r.path.contains('/block')).toList();
      expect(blockCalls, hasLength(1));
      expect(blockCalls.single.path, '/api/social/users/9/block');
    });

    testWidgets('block stays effective locally even if the server fails',
        (tester) async {
      final adapter = _RoutedAdapter(statusCode: 500);
      final (container, _) = await pumpProfile(
        tester,
        adapter: adapter,
        pushedExtras: [],
      );

      await tester.tap(find.byTooltip(
        const DefaultMaterialLocalizations().moreButtonTooltip,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Block'));
      await tester.pumpAndSettle();

      expect(container.read(blockedUsersProvider), contains('user_9'));
    });

    testWidgets('book CTA seeds the concierge with the contractor name',
        (tester) async {
      final pushedExtras = <Map<Object?, Object?>>[];
      await pumpProfile(
        tester,
        adapter: _RoutedAdapter(),
        pushedExtras: pushedExtras,
      );

      await tester.tap(find.text('Book a service'));
      await tester.pumpAndSettle();

      expect(pushedExtras, hasLength(1));
      expect(
        pushedExtras.single['prompt'],
        'I want to book Marcus Pro for a service',
      );
    });
  });
}
