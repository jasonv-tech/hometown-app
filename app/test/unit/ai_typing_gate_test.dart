import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/features/chat/data/ai_typing_gate.dart';

/// The chat polls a "the AI is generating" flag it can't clear itself. When the
/// server's flag sticks (a reply that never lands), the typing indicator used
/// to spin forever — the reported hang. The gate must stop showing it after a
/// bounded number of pulses, and behave normally for a real reply.
void main() {
  test('shows while the flag is fresh, then gives up if it sticks', () {
    final gate = AiTypingGate(maxTicks: 3);

    // A real reply is still generating over the first few pulses.
    expect(gate.showFor(aiGenerating: true), isTrue);
    expect(gate.showFor(aiGenerating: true), isTrue);
    expect(gate.showFor(aiGenerating: true), isTrue);
    // Past the cap the reply clearly isn't coming — stop the spinner.
    expect(gate.showFor(aiGenerating: true), isFalse);
    expect(gate.showFor(aiGenerating: true), isFalse);
  });

  test('a flag that clears resets the budget', () {
    final gate = AiTypingGate(maxTicks: 2);
    gate.showFor(aiGenerating: true);
    gate.showFor(aiGenerating: true);
    expect(gate.showFor(aiGenerating: true), isFalse, reason: 'stuck');

    // Server says done: not typing, and the budget is fresh again.
    expect(gate.showFor(aiGenerating: false), isFalse);
    expect(gate.showFor(aiGenerating: true), isTrue, reason: 'new generation');
  });

  test('a delivered reply (reset) lets the next generation show again', () {
    final gate = AiTypingGate(maxTicks: 2);
    gate.showFor(aiGenerating: true);
    gate.showFor(aiGenerating: true);
    expect(gate.showFor(aiGenerating: true), isFalse);

    gate.reset(); // a real message arrived
    expect(gate.showFor(aiGenerating: true), isTrue);
  });

  test('not generating never shows', () {
    final gate = AiTypingGate();
    for (var i = 0; i < 5; i++) {
      expect(gate.showFor(aiGenerating: false), isFalse);
    }
  });
}
