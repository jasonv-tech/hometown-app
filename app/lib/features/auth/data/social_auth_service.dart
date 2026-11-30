import 'package:google_sign_in/google_sign_in.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

part 'social_auth_service.g.dart';

/// The Google id token the backend exchanges for a session.
class GoogleResult {
  const GoogleResult(this.idToken);
  final String idToken;
}

/// The Apple credential the backend exchanges for a session.
class AppleResult {
  const AppleResult({
    required this.identityToken,
    this.authorizationCode,
    this.firstName,
    this.lastName,
    this.email,
  });
  final String identityToken;
  final String? authorizationCode;
  final String? firstName;
  final String? lastName;
  final String? email;
}

/// Wraps the native Google / Apple sign-in plugins behind [Result] so the UI
/// gets a clean success/cancel/failure instead of plugin-specific exceptions.
class SocialAuthService {
  bool _googleReady = false;

  Future<Result<GoogleResult>> google() async {
    try {
      if (!_googleReady) {
        await GoogleSignIn.instance.initialize(
          serverClientId: AppConfig.googleServerClientId,
        );
        _googleReady = true;
      }
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        return const Fail(
          Failure.unexpected(message: 'Google sign-in returned no token.'),
        );
      }
      return Success(GoogleResult(idToken));
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Fail(Failure.unexpected(message: '__canceled__'));
      }
      Log.w('Google sign-in failed: ${e.code}');
      return const Fail(
        Failure.unexpected(message: 'Google sign-in failed. Try again.'),
      );
    } on Object catch (e, st) {
      Log.e('Google sign-in error', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Google sign-in is not available.'),
      );
    }
  }

  Future<Result<AppleResult>> apple() async {
    try {
      final cred = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final token = cred.identityToken;
      if (token == null) {
        return const Fail(
          Failure.unexpected(message: 'Apple sign-in returned no token.'),
        );
      }
      return Success(
        AppleResult(
          identityToken: token,
          authorizationCode: cred.authorizationCode,
          firstName: cred.givenName,
          lastName: cred.familyName,
          email: cred.email,
        ),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const Fail(Failure.unexpected(message: '__canceled__'));
      }
      Log.w('Apple sign-in failed: ${e.code}');
      return const Fail(
        Failure.unexpected(message: 'Apple sign-in failed. Try again.'),
      );
    } on Object catch (e, st) {
      Log.e('Apple sign-in error', error: e, stackTrace: st);
      return const Fail(
        Failure.unexpected(message: 'Apple sign-in is not available.'),
      );
    }
  }
}

@riverpod
SocialAuthService socialAuthService(Ref ref) => SocialAuthService();
