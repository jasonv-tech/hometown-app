import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:hometown_workforce/core/config/app_config.dart';
import 'package:hometown_workforce/features/chat/data/ai_overrides.dart';
import 'package:hometown_workforce/features/chat/data/chat_repository.dart';

/// Jason: "the AI turns itself back on." The inbox polls every 5 seconds, and
/// each poll rewrote isAiActive from the server payload. Two holes: the payload
/// was read as `is_ai_chat || is_ai_active` (type OR state, so an AI thread was
/// pinned "on" forever), and a just-tapped toggle had no protection while the
/// POST was still in flight.
void main() {
  group('aiActiveFromPayload', () {
    test('an AI thread with the AI switched off reads OFF', () {
      // The bug: `is_ai_chat || is_ai_active` returned true here.
      expect(
        aiActiveFromPayload({'is_ai_chat': true, 'is_ai_active': false}),
        isFalse,
      );
    });

    test('an AI thread still answering reads ON', () {
      expect(
        aiActiveFromPayload({'is_ai_chat': true, 'is_ai_active': true}),
        isTrue,
      );
    });

    test('falls back to the thread type when the server sends no state', () {
      // An older server never sent is_ai_active for non-SMS threads.
      expect(aiActiveFromPayload({'is_ai_chat': true}), isTrue);
      expect(aiActiveFromPayload({'is_ai_chat': false}), isFalse);
    });

    test('an explicit null state is off, not "absent"', () {
      expect(
        aiActiveFromPayload({'is_ai_chat': true, 'is_ai_active': null}),
        isFalse,
      );
    });
  });

  group('AiOverrides', () {
    setUp(() async {
      Hive.init(
        './.dart_tool/hive_test_ai_${DateTime.now().microsecondsSinceEpoch}',
      );
      await Hive.openBox<dynamic>(HiveBoxes.settings);
    });

    tearDown(() async => Hive.deleteBoxFromDisk(HiveBoxes.settings));

    test('with no override the server wins', () {
      expect(AiOverrides.resolve('t1', server: true), isTrue);
      expect(AiOverrides.resolve('t1', server: false), isFalse);
    });

    test('a pending OFF survives a poll that still reports ON', () async {
      await AiOverrides.set('t1', active: false);
      expect(AiOverrides.resolve('t1', server: true), isFalse);
      expect(AiOverrides.settled('t1', server: true), isFalse);
    });

    test('the override is scoped to its own thread', () async {
      await AiOverrides.set('t1', active: false);
      expect(AiOverrides.resolve('t2', server: true), isTrue);
    });

    test('once the server agrees, it settles and hands control back', () async {
      await AiOverrides.set('t1', active: false);
      expect(AiOverrides.settled('t1', server: false), isTrue);
      await AiOverrides.clear('t1');
      // From here the server owns it, so an auto-resume can turn the AI on.
      expect(AiOverrides.resolve('t1', server: true), isTrue);
    });

    test('survives a rebuild of the map (persisted, not in-memory)', () async {
      await AiOverrides.set('t1', active: false);
      await AiOverrides.set('t2', active: true);
      expect(AiOverrides.get('t1'), isFalse);
      expect(AiOverrides.get('t2'), isTrue);
      await AiOverrides.clear('t1');
      expect(AiOverrides.get('t1'), isNull);
      expect(AiOverrides.get('t2'), isTrue);
    });
  });
}
