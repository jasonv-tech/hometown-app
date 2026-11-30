import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/storage/hive_service.dart';

/// The calendar's view granularity. Persisted to Hive settings so it sticks.
enum AgendaViewMode { month, week, day }

class AgendaViewModeNotifier extends Notifier<AgendaViewMode> {
  static const _key = 'agenda_view_mode';

  @override
  AgendaViewMode build() {
    final raw = HiveService.settings.get(_key) as String?;
    return AgendaViewMode.values
        .firstWhere((m) => m.name == raw, orElse: () => AgendaViewMode.week);
  }

  void set(AgendaViewMode mode) {
    state = mode;
    unawaited(HiveService.settings.put(_key, mode.name));
  }
}

final agendaViewModeProvider =
    NotifierProvider<AgendaViewModeNotifier, AgendaViewMode>(
  AgendaViewModeNotifier.new,
);
