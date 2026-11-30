import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/home_contractor/data/pending_actions.dart';

/// "Let's finish setting up" greeted people on every launch.
///
/// Jason, 30 August: "the 'finish your profile' pops up every time the app is
/// relaunched. Not a big deal, but it's something multiple people have asked me
/// about."
///
/// Two causes, and only one of them lives here.
///
/// The first was that verification did not survive a cold start: the map
/// written to Hive on sign-in left out contractor_verification_status, so every
/// restored session came back looking unverified and the "Get approved" card
/// was present for everyone, every time, however often it was dismissed. Fixed
/// in auth_controller.
///
/// The second is the dismissal itself. "Not now" bought exactly 24 hours, so
/// the screen returned on the next morning's first launch forever. It now holds
/// until the outstanding set is genuinely different, which is the only moment
/// there is something new to say.
///
/// What is asserted here is that decision — which set counts as the same one.
/// The Hive read and write around it are covered on device, because mocking
/// path_provider to exercise two lines of framework storage tests the
/// framework, not this.
void main() {
  group('the set that was dismissed', () {
    test('two identical sets match', () {
      expect(
        PendingActionSnooze.fingerprintOf(['verification', 'profile']),
        PendingActionSnooze.fingerprintOf(['verification', 'profile']),
      );
    });

    test('order does not make it a different set', () {
      expect(
        PendingActionSnooze.fingerprintOf(['profile', 'verification']),
        PendingActionSnooze.fingerprintOf(['verification', 'profile']),
        reason:
            'the same two tasks arriving in the other order would have '
            'reopened the screen on the very next launch',
      );
    });

    test('a new task makes it a different set', () {
      expect(
        PendingActionSnooze.fingerprintOf(['verification']),
        isNot(PendingActionSnooze.fingerprintOf(['verification', 'profile'])),
        reason: 'something new came up and the screen would have stayed quiet',
      );
    });

    test('resolving one makes it a different set', () {
      expect(
        PendingActionSnooze.fingerprintOf(['verification', 'profile']),
        isNot(PendingActionSnooze.fingerprintOf(['profile'])),
      );
    });

    test('an empty set is its own thing', () {
      expect(
        PendingActionSnooze.fingerprintOf(const []),
        isNot(PendingActionSnooze.fingerprintOf(['profile'])),
      );
    });
  });

  test('sign-out is given every key this class writes', () {
    // If a key written here is missing from this list, the next person to sign
    // in on the same phone inherits a stranger's dismissal.
    final keys = PendingActionSnooze.keysFor([
      PendingActionSnooze.welcomeAll,
      'verification',
    ]);

    expect(keys, contains('snooze_welcome_all_until'));
    expect(keys, contains('snooze_welcome_all_fingerprint'));
    expect(keys, contains('snooze_verification_until'));
    expect(keys, contains('snooze_verification_fingerprint'));
  });
}
