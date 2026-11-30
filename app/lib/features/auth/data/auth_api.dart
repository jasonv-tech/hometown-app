import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';

/// A successful authentication: the account plus its Sanctum token.
class AuthSession {
  const AuthSession(this.user, this.token);
  final AuthUser user;
  final String token;
}

/// Thin wrapper over the Laravel auth endpoints. Returns [Result] so the
/// controller never deals with raw [DioException]s.
class AuthApi {
  AuthApi(this._client);
  final ApiClient _client;

  /// Bad credentials come back as 401 {'error': 'Invalid credentials'} on the
  /// current backend and 404 {'error': 'User not found or inactive'} on the
  /// previous one — normalize both to [UnauthorizedFailure] so the sign-in
  /// page can show its dedicated copy instead of a network error.
  Future<Result<AuthSession>> login(String email, String password) async {
    final result = await _post(ApiEndpoints.login, {
      'email': email,
      'password': password,
    });
    return switch (result) {
      Fail(failure: UnauthorizedFailure()) ||
      Fail(failure: NetworkFailure(statusCode: 404)) => const Fail(
        Failure.unauthorized(message: 'Invalid credentials'),
      ),
      _ => result,
    };
  }

  Future<Result<AuthSession>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
    String? businessName,
    String? timezone,
  }) => _post(ApiEndpoints.register, {
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'password': password,
    'phone': phone,
    'is_contractor': role == UserRole.contractor,
    'business_name': ?businessName,
    'timezone': ?timezone,
  });

  Future<Result<AuthSession>> google(
    String idToken, {
    required UserRole role,
    String? businessName,
    String? timezone,
  }) => _post(ApiEndpoints.google, {
    'id_token': idToken,
    'is_contractor': role == UserRole.contractor,
    'business_name': ?businessName,
    'timezone': ?timezone,
  });

  Future<Result<AuthSession>> apple({
    required String identityToken,
    required UserRole role,
    String? authorizationCode,
    String? firstName,
    String? lastName,
    String? email,
    String? businessName,
    String? timezone,
  }) => _post(ApiEndpoints.apple, {
    'identity_token': identityToken,
    'authorization_code': ?authorizationCode,
    'is_contractor': role == UserRole.contractor,
    'business_name': ?businessName,
    'timezone': ?timezone,
    'user_data': {
      'firstName': ?firstName,
      'lastName': ?lastName,
      'email': ?email,
    },
  });

  /// Convert the signed-in consumer account into a pending contractor
  /// (creates the Company + onboarding state server-side).
  Future<Result<AuthUser>> becomeContractor(String businessName) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.becomeContractor,
        data: {'business_name': businessName},
      );
      final userJson = res.data?['user'];
      if (userJson is! Map<String, dynamic>) {
        return const Fail(
          Failure.unexpected(message: 'Unexpected response from the server.'),
        );
      }
      return Success(AuthUser.fromJson(userJson));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(
        Failure.unexpected(message: 'Something went wrong. Please try again.'),
      );
    }
  }

  /// Fetch the current account (used to refresh profile after cold start).
  Future<Result<AuthUser>> me() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.me,
      );
      final data = res.data ?? const {};
      final userJson = (data['user'] ?? data) as Map<String, dynamic>;
      return Success(AuthUser.fromJson(userJson));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(Failure.unexpected(message: 'Could not load account.'));
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post<void>(ApiEndpoints.logout);
    } on DioException catch (_) {
      // Best-effort: local sign-out proceeds regardless.
    }
  }

  Future<Result<AuthSession>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        path,
        data: body,
      );
      final data = res.data ?? const {};
      final token = data['token'] as String?;
      final userJson = data['user'] as Map<String, dynamic>?;
      if (token == null || userJson == null) {
        return const Fail(
          Failure.unexpected(message: 'Unexpected response from the server.'),
        );
      }
      return Success(AuthSession(AuthUser.fromJson(userJson), token));
    } on DioException catch (e) {
      return Fail(ApiClient.mapError(e));
    } on Object catch (_) {
      return const Fail(
        Failure.unexpected(message: 'Something went wrong. Please try again.'),
      );
    }
  }
}
