import 'package:dio/dio.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/network/api_endpoints.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'job_photos_repository.g.dart';

/// Job photos live in the cloud, not on the phone.
///
/// Unlike the rest of the job data this can't be offline-first: a photo is a
/// file, and the local path the camera hands back points at a cache the OS may
/// clear at any time. So a photo isn't really saved until it's uploaded — until
/// then the local path is only a preview.
class JobPhotosRepository {
  JobPhotosRepository(this._client);

  final ApiClient _client;

  /// Uploads one photo and returns its hosted URL.
  Future<Result<String>> upload(
    String jobClientId,
    String localPath, {
    String? kind,
  }) async {
    try {
      final form = FormData();
      form.files.add(
        MapEntry('file', await MultipartFile.fromFile(localPath)),
      );
      // before / during / after. Omitted when the app could not place the
      // photo, which the server files as a plain reference shot.
      if (kind != null) form.fields.add(MapEntry('kind', kind));
      final res = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.jobPhotos(jobClientId),
        data: form,
      );
      final url = (res.data?['data'] as Map?)?['url'] as String?;
      if (url == null || url.isEmpty) {
        return const Fail(Failure.unexpected(message: 'Upload returned no URL.'));
      }
      return Success(url);
    } on Object catch (e, st) {
      Log.e('jobPhotos.upload failed', error: e, stackTrace: st);
      return const Fail(Failure.network(message: 'Could not upload the photo.'));
    }
  }

  Future<Result<List<String>>> list(String jobClientId) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        ApiEndpoints.jobPhotos(jobClientId),
      );
      final data = (res.data?['data'] as List?) ?? const [];
      return Success([
        for (final p in data)
          if (p is Map && p['url'] is String) p['url'] as String,
      ]);
    } on Object catch (e, st) {
      Log.e('jobPhotos.list failed', error: e, stackTrace: st);
      return const Fail(Failure.network(message: 'Could not load the photos.'));
    }
  }
}

@riverpod
JobPhotosRepository jobPhotosRepository(Ref ref) =>
    JobPhotosRepository(ref.watch(apiClientProvider));
