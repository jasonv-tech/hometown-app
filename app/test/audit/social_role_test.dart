import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/features/auth/data/auth_api.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';
import 'package:hometown_workforce/features/auth/presentation/social_auth_buttons.dart';

class _NoTokenStorage extends SecureStorageService {
  @override
  Future<String?> readToken() async => null;
}

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.payload);

  final Map<String, dynamic> payload;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _consumerJson = {'id': 7, 'first_name': 'Ana', 'is_contractor': false};
const _contractorJson = {'id': 7, 'first_name': 'Ana', 'is_contractor': true};

(_CapturingAdapter, AuthApi) _apiWith(Map<String, dynamic> payload) {
  final adapter = _CapturingAdapter(payload);
  final client = ApiClient(_NoTokenStorage())..dio.httpClientAdapter = adapter;
  return (adapter, AuthApi(client));
}

void main() {
  group('AuthApi.google', () {
    test('sends the chosen contractor role and business name', () async {
      final (adapter, api) = _apiWith({'user': _consumerJson, 'token': 't'});

      await api.google(
        'tok-123',
        role: UserRole.contractor,
        businessName: 'Ana Plumbing',
      );

      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(adapter.requests.single.path, '/api/auth/google');
      expect(body['id_token'], 'tok-123');
      expect(body['is_contractor'], isTrue);
      expect(body['business_name'], 'Ana Plumbing');
    });

    test('sends is_contractor false for the consumer surface', () async {
      final (adapter, api) = _apiWith({'user': _consumerJson, 'token': 't'});

      await api.google('tok-123', role: UserRole.consumer);

      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(body['is_contractor'], isFalse);
      expect(body.containsKey('business_name'), isFalse);
    });
  });

  group('AuthApi.apple', () {
    test('sends identity_token + nested user_data per the prod contract',
        () async {
      final (adapter, api) = _apiWith({'user': _consumerJson, 'token': 't'});

      await api.apple(
        identityToken: 'apple-tok',
        role: UserRole.contractor,
        authorizationCode: 'code-1',
        firstName: 'Ana',
        lastName: 'Lopez',
        email: 'ana@example.com',
      );

      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(adapter.requests.single.path, '/api/auth/apple');
      expect(body['identity_token'], 'apple-tok');
      expect(body.containsKey('id_token'), isFalse);
      expect(body.containsKey('first_name'), isFalse);
      expect(body['is_contractor'], isTrue);
      expect(body['user_data'], {
        'firstName': 'Ana',
        'lastName': 'Lopez',
        'email': 'ana@example.com',
      });
    });

    test('omits absent Apple profile fields inside user_data', () async {
      final (adapter, api) = _apiWith({'user': _consumerJson, 'token': 't'});

      await api.apple(identityToken: 'apple-tok', role: UserRole.consumer);

      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(body['is_contractor'], isFalse);
      expect(body['user_data'], isEmpty);
    });
  });

  group('AuthApi.becomeContractor', () {
    test('posts the business name and returns the converted account',
        () async {
      final (adapter, api) = _apiWith({'user': _contractorJson});

      final result = await api.becomeContractor('Ana Plumbing');

      final req = adapter.requests.single;
      expect(req.path, '/api/profile/become-contractor');
      expect(req.data, {'business_name': 'Ana Plumbing'});
      expect(result, isA<Success<AuthUser>>());
      expect((result as Success<AuthUser>).value.isContractor, isTrue);
    });
  });

  group('socialPostAuthAction', () {
    const consumer = AuthUser(id: 7, firstName: 'Ana');
    const contractor = AuthUser(id: 7, firstName: 'Ana', isContractor: true);

    test('contractor surface with a consumer account requires conversion', () {
      expect(
        socialPostAuthAction(UserRole.contractor, consumer),
        SocialPostAuthAction.completeProProfile,
      );
    });

    test('contractor surface with a contractor account enters the dash', () {
      expect(
        socialPostAuthAction(UserRole.contractor, contractor),
        SocialPostAuthAction.enterContractor,
      );
    });

    test('consumer surface always lands on the consumer home', () {
      expect(
        socialPostAuthAction(UserRole.consumer, consumer),
        SocialPostAuthAction.enterConsumer,
      );
      expect(
        socialPostAuthAction(UserRole.consumer, contractor),
        SocialPostAuthAction.enterConsumer,
      );
    });
  });
}
