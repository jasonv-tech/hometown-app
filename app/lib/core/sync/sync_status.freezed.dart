// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncStatus {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatus()';
}


}

/// @nodoc
class $SyncStatusCopyWith<$Res>  {
$SyncStatusCopyWith(SyncStatus _, $Res Function(SyncStatus) __);
}


/// Adds pattern-matching-related methods to [SyncStatus].
extension SyncStatusPatterns on SyncStatus {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SyncIdle value)?  idle,TResult Function( SyncSyncing value)?  syncing,TResult Function( SyncSuccess value)?  success,TResult Function( SyncPaused value)?  paused,TResult Function( SyncFailing value)?  failing,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle(_that);case SyncSyncing() when syncing != null:
return syncing(_that);case SyncSuccess() when success != null:
return success(_that);case SyncPaused() when paused != null:
return paused(_that);case SyncFailing() when failing != null:
return failing(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SyncIdle value)  idle,required TResult Function( SyncSyncing value)  syncing,required TResult Function( SyncSuccess value)  success,required TResult Function( SyncPaused value)  paused,required TResult Function( SyncFailing value)  failing,}){
final _that = this;
switch (_that) {
case SyncIdle():
return idle(_that);case SyncSyncing():
return syncing(_that);case SyncSuccess():
return success(_that);case SyncPaused():
return paused(_that);case SyncFailing():
return failing(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SyncIdle value)?  idle,TResult? Function( SyncSyncing value)?  syncing,TResult? Function( SyncSuccess value)?  success,TResult? Function( SyncPaused value)?  paused,TResult? Function( SyncFailing value)?  failing,}){
final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle(_that);case SyncSyncing() when syncing != null:
return syncing(_that);case SyncSuccess() when success != null:
return success(_that);case SyncPaused() when paused != null:
return paused(_that);case SyncFailing() when failing != null:
return failing(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  syncing,TResult Function()?  success,TResult Function( String reason)?  paused,TResult Function( String message)?  failing,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle();case SyncSyncing() when syncing != null:
return syncing();case SyncSuccess() when success != null:
return success();case SyncPaused() when paused != null:
return paused(_that.reason);case SyncFailing() when failing != null:
return failing(_that.message);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  syncing,required TResult Function()  success,required TResult Function( String reason)  paused,required TResult Function( String message)  failing,}) {final _that = this;
switch (_that) {
case SyncIdle():
return idle();case SyncSyncing():
return syncing();case SyncSuccess():
return success();case SyncPaused():
return paused(_that.reason);case SyncFailing():
return failing(_that.message);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  syncing,TResult? Function()?  success,TResult? Function( String reason)?  paused,TResult? Function( String message)?  failing,}) {final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle();case SyncSyncing() when syncing != null:
return syncing();case SyncSuccess() when success != null:
return success();case SyncPaused() when paused != null:
return paused(_that.reason);case SyncFailing() when failing != null:
return failing(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class SyncIdle implements SyncStatus {
  const SyncIdle();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatus.idle()';
}


}




/// @nodoc


class SyncSyncing implements SyncStatus {
  const SyncSyncing();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncSyncing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatus.syncing()';
}


}




/// @nodoc


class SyncSuccess implements SyncStatus {
  const SyncSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatus.success()';
}


}




/// @nodoc


class SyncPaused implements SyncStatus {
  const SyncPaused({required this.reason});
  

 final  String reason;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncPausedCopyWith<SyncPaused> get copyWith => _$SyncPausedCopyWithImpl<SyncPaused>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncPaused&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,reason);

@override
String toString() {
  return 'SyncStatus.paused(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $SyncPausedCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncPausedCopyWith(SyncPaused value, $Res Function(SyncPaused) _then) = _$SyncPausedCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$SyncPausedCopyWithImpl<$Res>
    implements $SyncPausedCopyWith<$Res> {
  _$SyncPausedCopyWithImpl(this._self, this._then);

  final SyncPaused _self;
  final $Res Function(SyncPaused) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(SyncPaused(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SyncFailing implements SyncStatus {
  const SyncFailing({required this.message});
  

 final  String message;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncFailingCopyWith<SyncFailing> get copyWith => _$SyncFailingCopyWithImpl<SyncFailing>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncFailing&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SyncStatus.failing(message: $message)';
}


}

/// @nodoc
abstract mixin class $SyncFailingCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncFailingCopyWith(SyncFailing value, $Res Function(SyncFailing) _then) = _$SyncFailingCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SyncFailingCopyWithImpl<$Res>
    implements $SyncFailingCopyWith<$Res> {
  _$SyncFailingCopyWithImpl(this._self, this._then);

  final SyncFailing _self;
  final $Res Function(SyncFailing) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SyncFailing(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
