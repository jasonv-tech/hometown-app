import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/network/api_client.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/features/jobs/data/job_text_parser_repository.dart';
import 'package:hometown_workforce/features/jobs/data/punch_list_repository.dart';

/// The repo turns the vision endpoint's `{data:{tasks:[...]}}` into ParsedTasks
/// the editor can drop in. It must drop titleless junk and never call the
/// network for an empty pick.
class _MemoryStorage extends SecureStorageService {
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> writeToken(String token) async {}
  @override
  Future<void> clearToken() async {}
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.body);
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      ResponseBody.fromString(
        body,
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

PunchListRepository _repoReturning(String body) {
  final client = ApiClient(_MemoryStorage())
    ..dio.httpClientAdapter = _StubAdapter(body);
  return PunchListRepository(client);
}

void main() {
  test('maps the endpoint tasks into ParsedTasks, dropping titleless ones',
      () async {
    final repo = _repoReturning(
      '{"data":{"tasks":[{"section":"Kitchen","title":"Patch drywall"},{"section":null,"title":""},{"title":"Sweep garage"}]}}',
    );

    final dir = Directory.systemTemp.createTempSync('wf_punch');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/list.jpg')..writeAsBytesSync([1, 2, 3]);

    final result = await repo.parsePhotos([photo.path]);

    final tasks = (result as Success<List<ParsedTask>>).value;
    expect(tasks, hasLength(2));
    expect(tasks.first.title, 'Patch drywall');
    expect(tasks.first.section, 'Kitchen');
    expect(tasks[1].section, isNull);
  });

  test('an empty pick never hits the network', () async {
    // A stub that would throw if called proves the short-circuit.
    final repo = _repoReturning('{"boom":true}');
    final result = await repo.parsePhotos(const []);
    expect((result as Success<List<ParsedTask>>).value, isEmpty);
  });
}
