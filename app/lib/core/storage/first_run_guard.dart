import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';

/// iOS keychain entries survive an uninstall while Hive does not: without
/// this, a reinstalled (or resold) device looks anonymous but silently sends
/// the previous owner's bearer token. On the very first run with no signed-in
/// session, purge any leftover token before the app can make a request.
/// Existing signed-in installs (session box populated, flag absent) keep
/// their token.
Future<void> reconcileFirstRunToken(
  Box<dynamic> session,
  SecureStorageService storage,
) async {
  const key = 'first_run_done';
  if (session.get(key) == true) return;
  if (session.get('is_signed_in') != true) {
    await storage.clearToken();
  }
  await session.put(key, true);
}
