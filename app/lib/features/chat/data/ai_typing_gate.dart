/// Guards the AI "typing…" indicator against a server flag that never clears.
///
/// The chat has no realtime socket, so the screen polls a pulse every couple of
/// seconds; one field says whether the assistant is generating a reply. When
/// generation fails or stalls server-side, that flag can stay stuck `true`, and
/// the indicator would then spin forever — the "the AI is getting hung in the
/// app" a contractor reported. A real reply lands within a handful of pulses,
/// so if the flag stays up far past that, the reply isn't coming and we stop
/// showing it. Purely local and tick-based (not wall-clock) so it's
/// deterministic to test.
class AiTypingGate {
  AiTypingGate({this.maxTicks = 30}); // ~60s at one pulse every 2s

  /// How many consecutive "generating" pulses to trust before treating the
  /// flag as stuck. Chosen well beyond how long a real reply takes.
  final int maxTicks;

  int _ticks = 0;

  /// Whether to show the AI typing indicator for this pulse. Call exactly once
  /// per pulse with the server's `aiGenerating` flag.
  bool showFor({required bool aiGenerating}) {
    if (!aiGenerating) {
      _ticks = 0;
      return false;
    }
    _ticks++;
    return _ticks <= maxTicks;
  }

  /// A real reply arrived — reset so the next generation shows from scratch.
  void reset() => _ticks = 0;
}
