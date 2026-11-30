import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/features/subscription/data/entitlements_controller.dart';

/// Who answers for the pro: no assistant, the open edition's simple one, or
/// Hometown's. The server says which in its capabilities; an older server says
/// nothing, which means Hometown's.
enum AssistantMode { none, community, hometown }

/// Where estimates come from: nowhere, the Estimate API, or this install.
enum EstimatorMode { off, remote, local }

AssistantMode assistantModeOf(Object? value) => switch (value) {
  'none' || 'off' => AssistantMode.none,
  'community' => AssistantMode.community,
  _ => AssistantMode.hometown,
};

EstimatorMode estimatorModeOf(Object? value) => switch (value) {
  'off' => EstimatorMode.off,
  'remote' => EstimatorMode.remote,
  _ => EstimatorMode.local,
};

final assistantModeProvider = Provider<AssistantMode>(
  (ref) => assistantModeOf(
    ref.watch(entitlementsControllerProvider).config['assistant.mode'],
  ),
);

final estimatorModeProvider = Provider<EstimatorMode>(
  (ref) => estimatorModeOf(
    ref.watch(entitlementsControllerProvider).config['estimator.mode'],
  ),
);

/// Whether the actions that call a model belong on screen at all.
final assistantAvailableProvider = Provider<bool>(
  (ref) => ref.watch(assistantModeProvider) != AssistantMode.none,
);
