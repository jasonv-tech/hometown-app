import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';

/// A profile field the contractor still needs to fill in. `severity` mirrors
/// the backend ("required", "required_for_public_jobs", "recommended");
/// anything that isn't "recommended" actually blocks something (public jobs,
/// the business line, payouts) so we surface those first.
class MissingField {
  const MissingField({
    required this.key,
    required this.label,
    required this.why,
    required this.severity,
  });

  factory MissingField.fromJson(Map<String, dynamic> json) {
    return MissingField(
      key: (json['key'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
      why: (json['why'] as String?) ?? '',
      severity: (json['severity'] as String?) ?? 'recommended',
    );
  }

  final String key;
  final String label;
  final String why;
  final String severity;

  bool get isBlocking => severity != 'recommended';
}

/// How complete the contractor's profile is, as returned by GET
/// profileCompleteness. We only parse what the dashboard nudge needs.
class ProfileCompleteness {
  const ProfileCompleteness({required this.percent, required this.missing});

  factory ProfileCompleteness.fromJson(Map<String, dynamic> json) {
    final missing = (json['missing'] as List?) ?? const [];
    return ProfileCompleteness(
      percent: (json['percent'] as num?)?.toInt() ?? 0,
      missing: missing
          .whereType<Map<String, dynamic>>()
          .map(MissingField.fromJson)
          .toList(),
    );
  }

  final int percent;
  final List<MissingField> missing;
}

/// Fetches profile completeness. Manual [FutureProvider] (no codegen), same
/// shape as the phone-settings provider.
final profileCompletenessProvider =
    FutureProvider.autoDispose<ProfileCompleteness>((ref) async {
  final client = ref.watch(apiClientProvider);
  final res = await client.dio.get<Map<String, dynamic>>(
    ApiEndpoints.profileCompleteness,
  );
  // The API wraps the payload in {"data": {...}}.
  final body = res.data ?? const {};
  final data = (body['data'] as Map<String, dynamic>?) ?? body;
  return ProfileCompleteness.fromJson(data);
});
