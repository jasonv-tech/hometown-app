import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/storage/secure_storage_service.dart';
import 'package:hometown_workforce/features/notifications/data/notification_reply.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockStorage extends Mock implements SecureStorageService {}

void main() {
  late _MockDio dio;
  late _MockStorage storage;
  late NotificationReply reply;

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() {
    dio = _MockDio();
    storage = _MockStorage();
    reply = NotificationReply(dio: dio, storage: storage);
  });

  test('posts the reply to the thread with a bearer token', () async {
    when(() => storage.readToken()).thenAnswer((_) async => 'tok-123');
    when(
      () => dio.post<void>(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response<void>(requestOptions: RequestOptions()),
    );

    final ok = await reply.send(
      threadRemoteId: '42',
      text: '  on my way  ',
      language: 'es',
    );

    expect(ok, isTrue);
    final captured = verify(
      () => dio.post<void>(
        captureAny(),
        data: captureAny(named: 'data'),
        options: captureAny(named: 'options'),
      ),
    ).captured;
    expect(captured[0], contains('/42/'));
    expect(captured[1], {'message': 'on my way', 'language': 'es'});
    expect(
      (captured[2] as Options).headers?['Authorization'],
      'Bearer tok-123',
    );
  });

  test('does not send an empty message', () async {
    when(() => storage.readToken()).thenAnswer((_) async => 'tok-123');

    final ok = await reply.send(threadRemoteId: '42', text: '   ');

    expect(ok, isFalse);
    verifyNever(
      () => dio.post<void>(any(), data: any(named: 'data'), options: any(named: 'options')),
    );
  });

  test('does not send when there is no token', () async {
    when(() => storage.readToken()).thenAnswer((_) async => null);

    final ok = await reply.send(threadRemoteId: '42', text: 'hi');

    expect(ok, isFalse);
    verifyNever(
      () => dio.post<void>(any(), data: any(named: 'data'), options: any(named: 'options')),
    );
  });

  test('returns false when the server rejects the reply', () async {
    when(() => storage.readToken()).thenAnswer((_) async => 'tok-123');
    when(
      () => dio.post<void>(any(), data: any(named: 'data'), options: any(named: 'options')),
    ).thenThrow(DioException(requestOptions: RequestOptions()));

    final ok = await reply.send(threadRemoteId: '42', text: 'hi');

    expect(ok, isFalse);
  });
}
