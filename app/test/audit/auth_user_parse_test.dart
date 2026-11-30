import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/auth/domain/auth_user.dart';

/// Laravel serializes `decimal:N` columns as strings ("10.0"), so the login
/// payload can carry numeric company fields as String. AuthUser.fromJson must
/// tolerate that — a blind `as num` cast used to throw and surface as a bogus
/// "connection problem" on sign-in.
void main() {
  test('parses company decimals delivered as strings without throwing', () {
    final json = {
      'id': 563,
      'first_name': 'Marcus',
      'is_contractor': true,
      'company': {
        'name': 'Rivera Home Services',
        'service_radius_km': '10.0',
        'hourly_rate': null,
        'min_lead_minutes': 240,
      },
    };

    final user = AuthUser.fromJson(json);

    expect(user.id, 563);
    expect(user.isContractor, isTrue);
    expect(user.serviceRadiusMi, 6);
    expect(user.minLeadMinutes, 240);
  });

  test('still parses numeric decimals', () {
    final user = AuthUser.fromJson({
      'id': 1,
      'first_name': 'A',
      'is_contractor': true,
      'company': {
        'service_radius_km': 16.09,
        'hourly_rate': 85,
        'min_lead_minutes': 480,
      },
    });

    expect(user.serviceRadiusMi, 10);
    expect(user.hourlyRate, 85.0);
    expect(user.minLeadMinutes, 480);
  });
}
