import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

/// The installed version and platform, read once at start and sent with every
/// API call, so the server can ask an outdated app to update.
abstract final class AppVersion {
  static String current = '';

  static String get platform => Platform.isIOS ? 'ios' : 'android';

  static Future<void> load() async {
    try {
      current = (await PackageInfo.fromPlatform()).version;
    } on Object {
      current = '';
    }
  }
}
