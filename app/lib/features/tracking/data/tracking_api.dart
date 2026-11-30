import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tracking_api.g.dart';

/// The contractor's live position for an appointment, plus the server-computed
/// ETA and the geocoded destination, as the customer view consumes it.
class TrackingState {
  const TrackingState({
    required this.lat,
    required this.lng,
    required this.status,
    this.heading,
    this.etaSeconds,
    this.distanceMeters,
    this.destLat,
    this.destLng,
    this.destAddress,
    this.reportedAt,
  });

  factory TrackingState.fromJson(Map<String, dynamic> json) {
    final dest = json['destination'] as Map<String, dynamic>?;
    return TrackingState(
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      status: (json['status'] as String?) ?? 'en_route',
      heading: (json['heading'] as num?)?.toDouble(),
      etaSeconds: (json['eta_seconds'] as num?)?.toInt(),
      distanceMeters: (json['distance_meters'] as num?)?.toDouble(),
      destLat: (dest?['lat'] as num?)?.toDouble(),
      destLng: (dest?['lng'] as num?)?.toDouble(),
      destAddress: dest?['address'] as String?,
      reportedAt: json['reported_at'] as String?,
    );
  }

  final double lat;
  final double lng;
  final String status; // en_route | arrived | stopped
  final double? heading;
  final int? etaSeconds;
  final double? distanceMeters;
  final double? destLat;
  final double? destLng;
  final String? destAddress;
  final String? reportedAt;

  bool get isArrived => status == 'arrived';

  /// A value that changes each report — used as an Image key to bust the cache
  /// so the live map visibly refreshes as the pro moves.
  String get reportedAtKey => reportedAt ?? '$lat,$lng';
}

/// Talks to the live-tracking endpoints. The contractor pushes position; the
/// customer reads it. All calls fail soft so a flaky network never crashes the
/// live view.
class TrackingApi {
  TrackingApi(this._dio);
  final Dio _dio;

  /// Contractor pushes their current position; returns the server ETA/distance.
  Future<({int? etaSeconds, double? distanceMeters})> push(
    String appointmentId, {
    required double lat,
    required double lng,
    double? heading,
    double? speedMps,
    String status = 'en_route',
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.appointmentTracking(appointmentId),
        data: {
          'lat': lat,
          'lng': lng,
          'heading': ?heading,
          'speed_mps': ?speedMps,
          'status': status,
        },
      );
      return (
        etaSeconds: (res.data?['eta_seconds'] as num?)?.toInt(),
        distanceMeters: (res.data?['distance_meters'] as num?)?.toDouble(),
      );
    } on DioException catch (e) {
      Log.w('tracking.push failed: ${e.message}');
      return (etaSeconds: null, distanceMeters: null);
    }
  }

  /// Customer (or contractor) reads the latest position. Null when not sharing.
  Future<TrackingState?> show(String appointmentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.appointmentTracking(appointmentId),
      );
      final t = res.data?['tracking'] as Map<String, dynamic>?;
      return t == null ? null : TrackingState.fromJson(t);
    } on DioException catch (e) {
      Log.w('tracking.show failed: ${e.message}');
      return null;
    }
  }

  /// Contractor ends sharing (arrived / cancelled).
  Future<void> stop(String appointmentId) async {
    try {
      await _dio.delete<void>(ApiEndpoints.appointmentTracking(appointmentId));
    } on DioException catch (e) {
      Log.w('tracking.stop failed: ${e.message}');
    }
  }
}

@riverpod
TrackingApi trackingApi(Ref ref) => TrackingApi(ref.watch(apiClientProvider).dio);
