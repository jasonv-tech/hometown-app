import 'package:hometown_workforce/core/db/enums.dart';

/// The authenticated account, as returned by the Laravel `/login`, `/register`,
/// `/auth/google`, `/auth/apple`, and `/user` endpoints. Only the fields the app
/// actually uses are mapped; the backend returns more.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.isContractor = false,
    this.contractorStatus,
    this.verificationStatus,
    this.verificationRejectionReason,
    this.avatarUrl,
    this.businessName,
    this.hourlyRate,
    this.serviceAreaZip,
    this.serviceRadiusMi,
    this.minLeadMinutes,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    // Business fields live on the contractor's company in /user responses;
    // the Hive session cache stores them flat.
    final company = json['company'] is Map
        ? Map<String, dynamic>.from(json['company'] as Map)
        : const <String, dynamic>{};
    final radiusKm = _toDouble(company['service_radius_km']);
    return AuthUser(
      id: json['id'] as int,
      firstName: (json['first_name'] as String?) ?? '',
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      isContractor: json['is_contractor'] == true || json['is_contractor'] == 1,
      contractorStatus: json['contractor_status'] as String?,
      verificationStatus: json['contractor_verification_status'] as String?,
      verificationRejectionReason:
          json['verification_rejection_reason'] as String?,
      // Prefer the absolute avatar_url; fall back to the raw path for older
      // payloads (the app absolutizes elsewhere if needed).
      avatarUrl:
          (json['avatar_url'] as String?) ?? (json['profile_picture'] as String?),
      businessName:
          (json['business_name'] as String?) ?? (company['name'] as String?),
      hourlyRate: _toDouble(json['hourly_rate']) ??
          _toDouble(company['hourly_rate']),
      serviceAreaZip: (json['service_area_zip'] as String?) ??
          (company['zipcode'] as String?),
      serviceRadiusMi: _toInt(json['service_radius_mi']) ??
          (radiusKm == null ? null : (radiusKm / 1.60934).round()),
      minLeadMinutes: _toInt(json['min_lead_minutes']) ??
          _toInt(company['min_lead_minutes']),
    );
  }

  AuthUser copyWith({String? avatarUrl}) => AuthUser(
        id: id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        isContractor: isContractor,
        contractorStatus: contractorStatus,
        verificationStatus: verificationStatus,
        verificationRejectionReason: verificationRejectionReason,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        businessName: businessName,
        hourlyRate: hourlyRate,
        serviceAreaZip: serviceAreaZip,
        serviceRadiusMi: serviceRadiusMi,
        minLeadMinutes: minLeadMinutes,
      );

  final int id;
  final String firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final bool isContractor;
  final String? contractorStatus;

  /// `unverified` | `under_review` | `verified` | `rejected` — the admin trust
  /// signal. A verified pro is the only one customers can hire / refer to.
  final String? verificationStatus;
  final String? verificationRejectionReason;
  final String? avatarUrl;
  final String? businessName;
  final double? hourlyRate;
  final String? serviceAreaZip;
  final int? serviceRadiusMi;

  /// Minimum scheduling notice in minutes the contractor requires (240–5760),
  /// or null to use the platform default lead time.
  final int? minLeadMinutes;

  /// The remote owner id used to re-scope local Drift rows on sign-in.
  String get ownerId => 'user_$id';

  /// Which app surface this account defaults to.
  UserRole get defaultSurface =>
      isContractor ? UserRole.contractor : UserRole.consumer;

  String get displayName =>
      [firstName, lastName].where((s) => s != null && s.isNotEmpty).join(' ');

  // ---- Contractor trust state (drives the badge / status chip / gates) ----

  /// Approved & trusted: the only state in which customers can hire this pro
  /// and other pros can hand them work.
  bool get isVerifiedPro =>
      isContractor && verificationStatus == 'verified';

  /// Submitted documents, waiting on an admin decision.
  bool get isUnderReview =>
      isContractor && verificationStatus == 'under_review';

  /// A contractor who must still request approval to receive clients/referrals
  /// (never submitted, or was rejected). They can still use every internal tool.
  bool get needsApproval =>
      isContractor &&
      verificationStatus != 'verified' &&
      verificationStatus != 'under_review';

  bool get verificationRejected =>
      isContractor && verificationStatus == 'rejected';

  /// Laravel `decimal:N` casts serialize as strings ("10.0"), so numeric
  /// fields can arrive as num OR String — parse both, never cast blindly.
  static double? _toDouble(Object? v) => switch (v) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s),
    _ => null,
  };

  static int? _toInt(Object? v) => switch (v) {
    final num n => n.toInt(),
    final String s => int.tryParse(s) ?? double.tryParse(s)?.round(),
    _ => null,
  };
}
