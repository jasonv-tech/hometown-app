import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A local write the server rejected with 409 (it already had a newer copy).
/// Last-write-wins means the server's version is the source of truth, but
/// instead of dropping the user's edit silently we surface it so they can
/// re-apply it on top of the latest if they still want it.
@immutable
class SyncConflict {
  const SyncConflict({
    required this.operation,
    required this.payloadJson,
    required this.at,
  });

  /// e.g. 'job.update' — the wire op name.
  final String operation;

  /// The payload the user tried to send (so a reapply can replay it).
  final String payloadJson;
  final DateTime at;
}

/// Holds 409 conflicts surfaced during sync. The coordinator pushes to it; a
/// banner watches it and offers reapply/discard. In-memory by design — a
/// conflict that matters will recur on the next edit, and we never want stale
/// conflict prompts surviving a restart.
class SyncConflicts extends ChangeNotifier {
  final List<SyncConflict> _items = [];

  List<SyncConflict> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  SyncConflict? get latest => _items.isEmpty ? null : _items.last;

  void add(SyncConflict c) {
    _items.add(c);
    notifyListeners();
  }

  void discard(SyncConflict c) {
    _items.remove(c);
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}

/// The conflict store is a [ChangeNotifier]; widgets watch it with a
/// `ListenableBuilder`. Kept alive for the app's lifetime so a conflict
/// raised during a background sync survives until the user acts on it.
final syncConflictsProvider = Provider<SyncConflicts>((ref) {
  final conflicts = SyncConflicts();
  ref.onDispose(conflicts.dispose);
  return conflicts;
});
