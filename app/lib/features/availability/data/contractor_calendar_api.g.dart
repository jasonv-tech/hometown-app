// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contractor_calendar_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(contractorCalendarApi)
final contractorCalendarApiProvider = ContractorCalendarApiProvider._();

final class ContractorCalendarApiProvider
    extends
        $FunctionalProvider<
          ContractorCalendarApi,
          ContractorCalendarApi,
          ContractorCalendarApi
        >
    with $Provider<ContractorCalendarApi> {
  ContractorCalendarApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contractorCalendarApiProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contractorCalendarApiHash();

  @$internal
  @override
  $ProviderElement<ContractorCalendarApi> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContractorCalendarApi create(Ref ref) {
    return contractorCalendarApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContractorCalendarApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContractorCalendarApi>(value),
    );
  }
}

String _$contractorCalendarApiHash() =>
    r'd38cebcb99f6490dcaf2471af97bc9546bc8beac';

/// Family keyed by normalized month (year+month, day 1) so each visible month
/// fetches and caches its own appointments.

@ProviderFor(contractorEvents)
final contractorEventsProvider = ContractorEventsFamily._();

/// Family keyed by normalized month (year+month, day 1) so each visible month
/// fetches and caches its own appointments.

final class ContractorEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CalendarEvent>>,
          List<CalendarEvent>,
          FutureOr<List<CalendarEvent>>
        >
    with
        $FutureModifier<List<CalendarEvent>>,
        $FutureProvider<List<CalendarEvent>> {
  /// Family keyed by normalized month (year+month, day 1) so each visible month
  /// fetches and caches its own appointments.
  ContractorEventsProvider._({
    required ContractorEventsFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'contractorEventsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$contractorEventsHash();

  @override
  String toString() {
    return r'contractorEventsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CalendarEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CalendarEvent>> create(Ref ref) {
    final argument = this.argument as DateTime;
    return contractorEvents(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ContractorEventsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$contractorEventsHash() => r'b0260bfce7f9feab1462af9fe8d2491be6634fda';

/// Family keyed by normalized month (year+month, day 1) so each visible month
/// fetches and caches its own appointments.

final class ContractorEventsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CalendarEvent>>, DateTime> {
  ContractorEventsFamily._()
    : super(
        retry: null,
        name: r'contractorEventsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family keyed by normalized month (year+month, day 1) so each visible month
  /// fetches and caches its own appointments.

  ContractorEventsProvider call(DateTime month) =>
      ContractorEventsProvider._(argument: month, from: this);

  @override
  String toString() => r'contractorEventsProvider';
}
