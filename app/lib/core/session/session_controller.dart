import 'dart:async';

import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'session_controller.g.dart';

/// Which UI surface the user is currently in (contractor vs consumer).
@Riverpod(keepAlive: true)
class ActiveSurface extends _$ActiveSurface {
  static const _key = 'active_surface';

  @override
  UserRole build() {
    final raw = HiveService.session.get(_key) as String?;
    return raw == UserRole.consumer.name
        ? UserRole.consumer
        : UserRole.contractor;
  }

  Future<void> switchTo(UserRole role) async {
    state = role;
    await HiveService.session.put(_key, role.name);
  }
}

/// The Hive key holding the active owner id used to scope Drift rows.
const ownerUserIdKey = 'owner_user_id';

/// The local owner id used to scope every Drift row. For anonymous users this
/// is a stable temporary `local_<uuid>`; on sign-in it is replaced with the
/// real account id and existing rows are reassigned (docs/06 Rule 4).
/// Repositories watch this provider so they never touch a notifier directly.
@Riverpod(keepAlive: true)
String ownerUserId(Ref ref) {
  final existing = HiveService.session.get(ownerUserIdKey) as String?;
  if (existing != null) return existing;
  final id = 'local_${const Uuid().v4()}';
  unawaited(HiveService.session.put(ownerUserIdKey, id));
  return id;
}

/// Whether onboarding has been completed. Gates the initial route.
@Riverpod(keepAlive: true)
class OnboardingStatus extends _$OnboardingStatus {
  static const _key = 'onboarding_complete';

  @override
  bool build() => HiveService.session.get(_key) as bool? ?? false;

  Future<void> complete() async {
    state = true;
    await HiveService.session.put(_key, true);
  }

  Future<void> reset() async {
    state = false;
    await HiveService.session.delete(_key);
  }
}

/// Latched when the API returns 401 for an authenticated call (Sanctum token
/// revoked server-side). app.dart listens and forces a local re-login.
@Riverpod(keepAlive: true)
class SessionExpired extends _$SessionExpired {
  @override
  bool build() => false;

  void trigger() => state = true;

  void consume() => state = false;
}

/// The store link of the update the server requires, or null while the app
/// version is still served (a 426 from any call sets it).
@Riverpod(keepAlive: true)
class UpgradeRequired extends _$UpgradeRequired {
  @override
  String? build() => null;

  void require(String storeUrl) => state = storeUrl;
}

/// Whether a real (non-anonymous) account is signed in. Phase C wires the
/// actual auth state; for now it reflects the presence of a stored flag.
@Riverpod(keepAlive: true)
class IsSignedIn extends _$IsSignedIn {
  static const _key = 'is_signed_in';

  @override
  bool build() => HiveService.session.get(_key) as bool? ?? false;

  Future<void> set({required bool value}) async {
    state = value;
    await HiveService.session.put(_key, value);
  }
}
