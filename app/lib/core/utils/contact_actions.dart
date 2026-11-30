import 'dart:io';

import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launchers for the standard contact verbs: call, text, email, directions.
/// No `canLaunchUrl` pre-gate — on modern Android/iOS that check fails unless
/// the scheme is declared in the manifests, and we declare them; `launchUrl`
/// itself reports failure.
abstract final class ContactActions {
  static Future<bool> call(String phone) =>
      _open(Uri(scheme: 'tel', path: phone));

  static Future<bool> sms(String phone, {String? body}) => _open(
    Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: body == null ? null : {'body': body},
    ),
  );

  static Future<bool> email(String to, {String? subject}) => _open(
    Uri(scheme: 'mailto', path: to, query: subject == null ? null : 'subject=$subject'),
  );

  /// Opens an http(s) URL in the browser (e.g. a retailer product page).
  static Future<bool> openUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return Future.value(false);
    return _open(uri);
  }

  /// Opens the address in the platform maps app.
  static Future<bool> map(String address) {
    final q = Uri.encodeComponent(address);
    final uri = Platform.isIOS
        ? Uri.parse('https://maps.apple.com/?q=$q')
        : Uri.parse('geo:0,0?q=$q');
    return _open(uri);
  }

  /// Turn-by-turn navigation to a coordinate (live voice guidance + rerouting),
  /// unlike [map] which just drops a search pin. `google.navigation:` starts
  /// driving directions straight away; when that scheme isn't handled (e.g. no
  /// Google Maps app on iOS) it falls back to a universal Maps URL the browser
  /// or Apple Maps can take. Here `canLaunchUrl` is a real branch between two
  /// targets, not the pre-gate the other verbs avoid.
  static Future<bool> navigate({required double lat, required double lng}) async {
    final nav = Uri.parse('google.navigation:q=$lat,$lng&mode=d');
    final web = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );
    try {
      if (await canLaunchUrl(nav)) {
        return await launchUrl(nav, mode: LaunchMode.externalApplication);
      }
    } on Object catch (e) {
      Log.w('ContactActions.navigate could not check $nav: $e');
    }
    return _open(web);
  }

  static Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object catch (e) {
      Log.w('ContactActions could not open $uri: $e');
      return false;
    }
  }
}
