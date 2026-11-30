import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/features/availability/data/contractor_calendar_api.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

Response<Map<String, dynamic>> _response(List<Map<String, dynamic>> events) =>
    Response(
      data: {'events': events},
      statusCode: 200,
      requestOptions: RequestOptions(),
    );

Map<String, dynamic> _event(String id, DateTime start) => {
  'id': id,
  'title': 'Deck repair · Client',
  'start': start.toIso8601String(),
  'end': start.add(const Duration(hours: 1)).toIso8601String(),
  'status': 'scheduled',
};

void main() {
  late _MockDio dio;
  late ContractorCalendarApi api;
  late Box<dynamic> box;

  setUpAll(() {
    Hive.init('./.dart_tool/hive_test_calendar');
    registerFallbackValue(RequestOptions());
  });

  setUp(() async {
    box = await Hive.openBox<dynamic>(HiveBoxes.cache);
    await box.clear();
    dio = _MockDio();
    api = ContractorCalendarApi(dio);
  });

  tearDown(() async => box.deleteFromDisk());

  Map<String, dynamic> stubAndCapture(List<Map<String, dynamic>> events) {
    final captured = <String, dynamic>{};
    when(
      () => dio.get<Map<String, dynamic>>(
        any(),
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer((inv) async {
      captured.addAll(
        inv.namedArguments[#queryParameters] as Map<String, dynamic>,
      );
      return _response(events);
    });
    return captured;
  }

  group('ContractorCalendarApi.eventsForMonth', () {
    test(
      'always sends a start/end range covering the whole visible grid',
      () async {
        final params = stubAndCapture(const []);

        await api.eventsForMonth(DateTime(2026, 8));

        final start = DateTime.parse(params['start'] as String);
        final end = DateTime.parse(params['end'] as String);
        expect(start.isBefore(DateTime(2026, 8)), isTrue);
        expect(end.isAfter(DateTime(2026, 8, 31, 23, 59)), isTrue);
        expect(
          start.isBefore(DateTime(2026, 7, 26)),
          isTrue,
          reason: 'covers the leading adjacent-month cells of the grid',
        );
        expect(
          end.isAfter(DateTime(2026, 9, 14)) || end == DateTime(2026, 9, 14),
          isTrue,
          reason: 'covers the trailing adjacent-month cells of the grid',
        );
      },
    );

    test(
      'a future month returns that month appointments (not just today)',
      () async {
        final futureStart = DateTime(2026, 8, 12, 10);
        stubAndCapture([_event('a1', futureStart)]);

        final events = await api.eventsForMonth(DateTime(2026, 8));

        expect(events, hasLength(1));
        expect(events.single.id, 'a1');
        expect(events.single.start, futureStart);
      },
    );

    test('offline fallback is keyed per month and does not collide', () async {
      stubAndCapture([_event('jul-1', DateTime(2026, 7, 3, 9))]);
      await api.eventsForMonth(DateTime(2026, 7));

      stubAndCapture([_event('aug-1', DateTime(2026, 8, 20, 14))]);
      await api.eventsForMonth(DateTime(2026, 8));

      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      final july = await api.eventsForMonth(DateTime(2026, 7));
      final august = await api.eventsForMonth(DateTime(2026, 8));
      final september = await api.eventsForMonth(DateTime(2026, 9));

      expect(july.map((e) => e.id), ['jul-1']);
      expect(august.map((e) => e.id), ['aug-1']);
      expect(september, isEmpty);
    });
  });

  group('contractorEventsProvider family', () {
    test('normalizes the month key and caches per month', () async {
      final params = stubAndCapture([_event('a1', DateTime(2026, 8, 12, 10))]);
      final container = ProviderContainer(
        overrides: [contractorCalendarApiProvider.overrideWithValue(api)],
      );
      addTearDown(container.dispose);
      final sub = container.listen(
        contractorEventsProvider(DateTime(2026, 8)),
        (_, _) {},
      );
      addTearDown(sub.close);

      final events = await container.read(
        contractorEventsProvider(DateTime(2026, 8)).future,
      );

      expect(events.single.id, 'a1');
      final start = DateTime.parse(params['start'] as String);
      expect(start.month, 7, reason: 'padded range starts in late July');

      await container.read(
        contractorEventsProvider(DateTime(2026, 8)).future,
      );
      verify(
        () => dio.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).called(1);
    });
  });
}
