import 'dart:async';
import 'dart:convert';

import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/core/sync/pull_worker.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/device_timezone.dart';
import 'package:hometown_workforce/features/account/data/account_repository.dart';
import 'package:hometown_workforce/features/auth/data/auth_api.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';
import 'package:hometown_workforce/features/home_contractor/data/pending_actions.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

@riverpod
AuthApi authApi(Ref ref) => AuthApi(ref.watch(apiClientProvider));

/// The signed-in account, or null when anonymous. Long-lived: auth state is
/// read by the router and the sync coordinator. Restores from Hive on cold
/// start so the UI never blocks on the network (docs/06 Rule 3).
@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  static const _userKey = 'auth_user';

  @override
  AuthUser? build() {
    final cached = HiveService.session.get(_userKey);
    if (cached is Map) {
      return AuthUser.fromJson(Map<String, dynamic>.from(cached));
    }
    return null;
  }

  Future<Result<AuthUser>> login(String email, String password) =>
      _complete(() => ref.read(authApiProvider).login(email, password));

  Future<Result<AuthUser>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
    String? businessName,
  }) => _complete(
    () async => ref
        .read(authApiProvider)
        .register(
          firstName: firstName,
          lastName: lastName,
          email: email,
          password: password,
          phone: phone,
          role: role,
          businessName: businessName,
          timezone: await deviceTimezone(),
        ),
  );

  Future<Result<AuthUser>> google(String idToken, {required UserRole role}) =>
      _complete(
        () async => ref
            .read(authApiProvider)
            .google(idToken, role: role, timezone: await deviceTimezone()),
      );

  Future<Result<AuthUser>> apple({
    required String identityToken,
    required UserRole role,
    String? authorizationCode,
    String? firstName,
    String? lastName,
    String? email,
  }) => _complete(
    () async => ref
        .read(authApiProvider)
        .apple(
          identityToken: identityToken,
          role: role,
          authorizationCode: authorizationCode,
          firstName: firstName,
          lastName: lastName,
          email: email,
          timezone: await deviceTimezone(),
        ),
  );

  /// Convert the account to a pending contractor and adopt the fresh profile
  /// so the session never keeps pretending the backend role is different.
  Future<Result<AuthUser>> becomeContractor(String businessName) async {
    final result = await ref
        .read(authApiProvider)
        .becomeContractor(businessName);
    if (result case Success(:final value)) {
      await HiveService.session.put(_userKey, _userToMap(value));
      state = value;
    }
    return result;
  }

  Future<void> reconcileTimezone() async {
    final tz = await deviceTimezone();
    if (tz == null) return;
    await ref.read(accountRepositoryProvider).updateProfile(timezone: tz);
  }

  /// Refresh the cached profile from the server (contractor_status and
  /// profile edits made elsewhere never updated after cold start otherwise).
  Future<void> refreshProfile() async {
    final result = await ref.read(authApiProvider).me();
    if (result case Success(:final value)) {
      await HiveService.session.put(_userKey, _userToMap(value));
      state = value;
    }
  }

  /// Apply a fresh avatar URL to the session immediately (cloud is the source
  /// of truth) and persist so it survives a cold start.
  Future<void> setAvatarUrl(String url) async {
    final u = state;
    if (u == null) return;
    final next = u.copyWith(avatarUrl: url);
    state = next;
    await HiveService.session.put(_userKey, _userToMap(next));
  }

  /// Sign out: drain pending writes best-effort, then revoke the server token
  /// and clear session state. Local Drift data is intentionally kept
  /// (docs/06 Scenario C) but stays scoped to the signed-out owner id, and
  /// the outbox is cleared so queued writes can never replay under a
  /// different account's token.
  Future<void> signOut() async {
    // Best-effort flush of pending writes + server logout — but NEVER let a
    // network failure here block the sign-out. The local session must clear
    // regardless (otherwise tapping "Sign out" offline does nothing).
    try {
      await ref.read(syncCoordinatorProvider.notifier).syncNow();
    } on Object catch (_) {
      /* offline: writes stay queued locally */
    }
    try {
      await ref.read(authApiProvider).logout();
    } on Object catch (_) {
      /* token is cleared locally below anyway */
    }

    await ref.read(appDatabaseProvider).clearOutbox();
    await ref.read(secureStorageProvider).clearToken();
    await HiveService.session.delete(_userKey);
    await HiveService.session.delete(ownerUserIdKey);
    ref.invalidate(ownerUserIdProvider);
    await PullWorker.resetCursor();

    // Clear the account-scoped Hive boxes too — these live in Hive, not the
    // cloud, so without this the next user of the device inherits the previous
    // account's cached schedule/projects and discovery data. (settings —
    // theme, locale, notification + onboarding prefs — is device-scoped and
    // intentionally kept.)
    await Future.wait<void>([
      HiveService.cache.clear(),
      HiveService.discovery.clear(),
    ]);
    // Account-scoped flags living in the shared `settings` box (which also holds
    // device-scoped theme/locale we must keep) — clear only these so they don't
    // leak to the next user of the device.
    await Future.wait<void>([
      for (final k in [
        'blocked_owner_ids',
        'hidden_post_remote_ids',
        'availability_prompt_dismissed',
        // Setup dismissals are per person, not per phone. They used to survive
        // sign-out, so the next contractor to log in on a shared device
        // inherited a stranger's "Not now" and was never shown the screen.
        ...PendingActionSnooze.keysFor(const [
          PendingActionSnooze.welcomeAll,
          'verification',
          'profile',
          'availability',
        ]),
      ])
        HiveService.settings.delete(k),
    ]);
    // Drop the subscription tier (memory + Hive mirror) and detach RevenueCat,
    // so a paid account's "Workforce pro" never leaks to the next session.
    await ref.read(entitlementsControllerProvider.notifier).onSignedOut();

    await ref.read(isSignedInProvider.notifier).set(value: false);
    state = null;
  }

  /// Local-only sign-out for a revoked token. Unlike [signOut] it never calls
  /// the server and keeps the outbox, owner id and Drift data intact, so
  /// queued writes replay once the user signs back in.
  Future<void> expireSession() async {
    await ref.read(secureStorageProvider).clearToken();
    await HiveService.session.delete(_userKey);
    await ref.read(isSignedInProvider.notifier).set(value: false);
    state = null;
  }

  /// Persist the session, reassign anonymous rows to the real account, enqueue
  /// them for cloud sync, and flip the signed-in flag.
  Future<Result<AuthUser>> _complete(
    Future<Result<AuthSession>> Function() call,
  ) async {
    final result = await call();
    switch (result) {
      case Fail(:final failure):
        return Fail(failure);
      case Success(:final value):
        await _onSignedIn(value);
        return Success(value.user);
    }
  }

  Future<void> _onSignedIn(AuthSession session) async {
    await ref.read(secureStorageProvider).writeToken(session.token);
    await HiveService.session.put(_userKey, _userToMap(session.user));

    await _reassignAnonymousData(session.user.ownerId);

    await HiveService.session.put(ownerUserIdKey, session.user.ownerId);
    ref.invalidate(ownerUserIdProvider);

    await ref.read(isSignedInProvider.notifier).set(value: true);
    state = session.user;

    // Register this device for push NOW. _initNotifications() in app.dart only
    // registers if the user was already signed in at startup, so a fresh login
    // (or warm start then login) otherwise never got a token — which is why
    // contractors stopped receiving push for incoming texts.
    unawaited(
      ref.read(notificationServiceProvider).registerToken(),
    );

    // Align RevenueCat with this account + refresh entitlements.
    unawaited(
      ref
          .read(entitlementsControllerProvider.notifier)
          .onSignedIn('${session.user.id}'),
    );

    // Push the reassigned rows + pull anything already on the account.
    unawaited(ref.read(syncCoordinatorProvider.notifier).syncNow());
  }

  /// Move every `local_*` row to the account's owner id and enqueue each for
  /// the cloud (docs/06 Rule 4). No-op if the user was never anonymous.
  Future<void> _reassignAnonymousData(String toOwner) async {
    final from = HiveService.session.get(ownerUserIdKey) as String?;
    if (from == null || !from.startsWith('local_')) return;

    final db = ref.read(appDatabaseProvider);
    final moved = await db.reassignOwner(from, toOwner);
    final outbox = ref.read(outboxProvider);

    for (final c in moved.customers) {
      await outbox.enqueue(SyncOperation.customerCreate, {
        'client_id': c.remoteId,
        'first_name': c.firstName,
        'last_name': c.lastName,
        'phone': c.phone,
        'email': c.email,
        'address': c.address,
        'notes': c.notes,
        'updated_at_ms': c.updatedAt.millisecondsSinceEpoch,
      });
    }
    for (final j in moved.jobs) {
      await outbox.enqueue(SyncOperation.jobCreate, {
        'client_id': j.remoteId,
        'service_title': j.serviceTitle,
        'status': j.status.name,
        'scheduled_at': j.scheduledAt?.toUtc().toIso8601String(),
        'price_min': j.priceMin,
        'price_max': j.priceMax,
        'notes': j.notes,
        'updated_at_ms': j.updatedAt.millisecondsSinceEpoch,
      });
    }
    for (final e in moved.estimates) {
      await outbox.enqueue(SyncOperation.estimateCreate, {
        'client_id': e.remoteId,
        'status': e.status.name,
        'service_title': e.serviceTitle,
        'service_description': e.serviceDescription,
        'labor_total': e.laborTotal,
        'materials_total': e.materialsTotal,
        'markup_pct': e.markupPct,
        'price_min': e.priceMin,
        'price_max': e.priceMax,
        'confidence': e.confidence.name,
        'updated_at_ms': e.updatedAt.millisecondsSinceEpoch,
      });
    }
    for (final i in moved.invoices) {
      await outbox.enqueue(SyncOperation.invoiceCreate, {
        'client_id': i.remoteId,
        'status': i.status.name,
        'total_cents': i.totalCents,
        'updated_at_ms': i.updatedAt.millisecondsSinceEpoch,
      });
    }
    final a = moved.availability;
    if (a != null) {
      await outbox.enqueue(SyncOperation.availabilityUpdate, {
        'work_days': jsonDecode(a.workDaysJson),
        'slots': jsonDecode(a.slotsJson),
        'vacation_days': jsonDecode(a.vacationDaysJson ?? '[]'),
        'busy_slots': jsonDecode(a.busySlotsJson ?? '[]'),
        'is_active': a.isActive,
        'updated_at_ms': a.updatedAt.millisecondsSinceEpoch,
      });
    }
  }

  Map<String, dynamic> _userToMap(AuthUser u) => {
    'id': u.id,
    'first_name': u.firstName,
    'last_name': u.lastName,
    'email': u.email,
    'phone': u.phone,
    'is_contractor': u.isContractor,
    'contractor_status': u.contractorStatus,
    'profile_picture': u.avatarUrl,
    'business_name': u.businessName,
    'hourly_rate': u.hourlyRate,
    'service_area_zip': u.serviceAreaZip,
    'service_radius_mi': u.serviceRadiusMi,
    // Verification has to survive a cold start.
    //
    // fromJson reads this key, and leaving it out of the map meant every
    // restored session came back with verificationStatus null — so isVerifiedPro
    // was false for a verified pro until refreshProfile() landed from the
    // network. The "Get approved" card is driven off exactly that, which is why
    // "Let's finish setting up" greeted people on every single launch no matter
    // how many times they dismissed it.
    'contractor_verification_status': u.verificationStatus,
    'verification_rejection_reason': u.verificationRejectionReason,
    'min_lead_minutes': u.minLeadMinutes,
  };
}

/// Convenience: whether an account is signed in, derived from [Auth].
@riverpod
bool isAuthenticated(Ref ref) => ref.watch(authProvider) != null;
