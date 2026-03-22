// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_query_type.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Mora implements DiagnosticableTreeMixin {

 String get text; String? get consonant;@JsonKey(name: 'consonant_length') double? get consonantLength; String get vowel;@JsonKey(name: 'vowel_length') double get vowelLength; double get pitch;
/// Create a copy of Mora
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoraCopyWith<Mora> get copyWith => _$MoraCopyWithImpl<Mora>(this as Mora, _$identity);

  /// Serializes this Mora to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'Mora'))
    ..add(DiagnosticsProperty('text', text))..add(DiagnosticsProperty('consonant', consonant))..add(DiagnosticsProperty('consonantLength', consonantLength))..add(DiagnosticsProperty('vowel', vowel))..add(DiagnosticsProperty('vowelLength', vowelLength))..add(DiagnosticsProperty('pitch', pitch));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Mora&&(identical(other.text, text) || other.text == text)&&(identical(other.consonant, consonant) || other.consonant == consonant)&&(identical(other.consonantLength, consonantLength) || other.consonantLength == consonantLength)&&(identical(other.vowel, vowel) || other.vowel == vowel)&&(identical(other.vowelLength, vowelLength) || other.vowelLength == vowelLength)&&(identical(other.pitch, pitch) || other.pitch == pitch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,consonant,consonantLength,vowel,vowelLength,pitch);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'Mora(text: $text, consonant: $consonant, consonantLength: $consonantLength, vowel: $vowel, vowelLength: $vowelLength, pitch: $pitch)';
}


}

/// @nodoc
abstract mixin class $MoraCopyWith<$Res>  {
  factory $MoraCopyWith(Mora value, $Res Function(Mora) _then) = _$MoraCopyWithImpl;
@useResult
$Res call({
 String text, String? consonant,@JsonKey(name: 'consonant_length') double? consonantLength, String vowel,@JsonKey(name: 'vowel_length') double vowelLength, double pitch
});




}
/// @nodoc
class _$MoraCopyWithImpl<$Res>
    implements $MoraCopyWith<$Res> {
  _$MoraCopyWithImpl(this._self, this._then);

  final Mora _self;
  final $Res Function(Mora) _then;

/// Create a copy of Mora
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? consonant = freezed,Object? consonantLength = freezed,Object? vowel = null,Object? vowelLength = null,Object? pitch = null,}) {
  return _then(_self.copyWith(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,consonant: freezed == consonant ? _self.consonant : consonant // ignore: cast_nullable_to_non_nullable
as String?,consonantLength: freezed == consonantLength ? _self.consonantLength : consonantLength // ignore: cast_nullable_to_non_nullable
as double?,vowel: null == vowel ? _self.vowel : vowel // ignore: cast_nullable_to_non_nullable
as String,vowelLength: null == vowelLength ? _self.vowelLength : vowelLength // ignore: cast_nullable_to_non_nullable
as double,pitch: null == pitch ? _self.pitch : pitch // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Mora].
extension MoraPatterns on Mora {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Mora value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Mora() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Mora value)  $default,){
final _that = this;
switch (_that) {
case _Mora():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Mora value)?  $default,){
final _that = this;
switch (_that) {
case _Mora() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  String? consonant, @JsonKey(name: 'consonant_length')  double? consonantLength,  String vowel, @JsonKey(name: 'vowel_length')  double vowelLength,  double pitch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Mora() when $default != null:
return $default(_that.text,_that.consonant,_that.consonantLength,_that.vowel,_that.vowelLength,_that.pitch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  String? consonant, @JsonKey(name: 'consonant_length')  double? consonantLength,  String vowel, @JsonKey(name: 'vowel_length')  double vowelLength,  double pitch)  $default,) {final _that = this;
switch (_that) {
case _Mora():
return $default(_that.text,_that.consonant,_that.consonantLength,_that.vowel,_that.vowelLength,_that.pitch);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  String? consonant, @JsonKey(name: 'consonant_length')  double? consonantLength,  String vowel, @JsonKey(name: 'vowel_length')  double vowelLength,  double pitch)?  $default,) {final _that = this;
switch (_that) {
case _Mora() when $default != null:
return $default(_that.text,_that.consonant,_that.consonantLength,_that.vowel,_that.vowelLength,_that.pitch);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Mora with DiagnosticableTreeMixin implements Mora {
  const _Mora({required this.text, required this.consonant, @JsonKey(name: 'consonant_length') required this.consonantLength, required this.vowel, @JsonKey(name: 'vowel_length') required this.vowelLength, required this.pitch});
  factory _Mora.fromJson(Map<String, dynamic> json) => _$MoraFromJson(json);

@override final  String text;
@override final  String? consonant;
@override@JsonKey(name: 'consonant_length') final  double? consonantLength;
@override final  String vowel;
@override@JsonKey(name: 'vowel_length') final  double vowelLength;
@override final  double pitch;

/// Create a copy of Mora
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoraCopyWith<_Mora> get copyWith => __$MoraCopyWithImpl<_Mora>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoraToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'Mora'))
    ..add(DiagnosticsProperty('text', text))..add(DiagnosticsProperty('consonant', consonant))..add(DiagnosticsProperty('consonantLength', consonantLength))..add(DiagnosticsProperty('vowel', vowel))..add(DiagnosticsProperty('vowelLength', vowelLength))..add(DiagnosticsProperty('pitch', pitch));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Mora&&(identical(other.text, text) || other.text == text)&&(identical(other.consonant, consonant) || other.consonant == consonant)&&(identical(other.consonantLength, consonantLength) || other.consonantLength == consonantLength)&&(identical(other.vowel, vowel) || other.vowel == vowel)&&(identical(other.vowelLength, vowelLength) || other.vowelLength == vowelLength)&&(identical(other.pitch, pitch) || other.pitch == pitch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,consonant,consonantLength,vowel,vowelLength,pitch);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'Mora(text: $text, consonant: $consonant, consonantLength: $consonantLength, vowel: $vowel, vowelLength: $vowelLength, pitch: $pitch)';
}


}

/// @nodoc
abstract mixin class _$MoraCopyWith<$Res> implements $MoraCopyWith<$Res> {
  factory _$MoraCopyWith(_Mora value, $Res Function(_Mora) _then) = __$MoraCopyWithImpl;
@override @useResult
$Res call({
 String text, String? consonant,@JsonKey(name: 'consonant_length') double? consonantLength, String vowel,@JsonKey(name: 'vowel_length') double vowelLength, double pitch
});




}
/// @nodoc
class __$MoraCopyWithImpl<$Res>
    implements _$MoraCopyWith<$Res> {
  __$MoraCopyWithImpl(this._self, this._then);

  final _Mora _self;
  final $Res Function(_Mora) _then;

/// Create a copy of Mora
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? consonant = freezed,Object? consonantLength = freezed,Object? vowel = null,Object? vowelLength = null,Object? pitch = null,}) {
  return _then(_Mora(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,consonant: freezed == consonant ? _self.consonant : consonant // ignore: cast_nullable_to_non_nullable
as String?,consonantLength: freezed == consonantLength ? _self.consonantLength : consonantLength // ignore: cast_nullable_to_non_nullable
as double?,vowel: null == vowel ? _self.vowel : vowel // ignore: cast_nullable_to_non_nullable
as String,vowelLength: null == vowelLength ? _self.vowelLength : vowelLength // ignore: cast_nullable_to_non_nullable
as double,pitch: null == pitch ? _self.pitch : pitch // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$AccentPhrase implements DiagnosticableTreeMixin {

 List<Mora> get moras; int get accent;@JsonKey(name: 'pause_mora') Mora? get pauseMora;@JsonKey(name: 'is_interrogative') bool get isInterrogative;
/// Create a copy of AccentPhrase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccentPhraseCopyWith<AccentPhrase> get copyWith => _$AccentPhraseCopyWithImpl<AccentPhrase>(this as AccentPhrase, _$identity);

  /// Serializes this AccentPhrase to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AccentPhrase'))
    ..add(DiagnosticsProperty('moras', moras))..add(DiagnosticsProperty('accent', accent))..add(DiagnosticsProperty('pauseMora', pauseMora))..add(DiagnosticsProperty('isInterrogative', isInterrogative));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccentPhrase&&const DeepCollectionEquality().equals(other.moras, moras)&&(identical(other.accent, accent) || other.accent == accent)&&(identical(other.pauseMora, pauseMora) || other.pauseMora == pauseMora)&&(identical(other.isInterrogative, isInterrogative) || other.isInterrogative == isInterrogative));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(moras),accent,pauseMora,isInterrogative);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AccentPhrase(moras: $moras, accent: $accent, pauseMora: $pauseMora, isInterrogative: $isInterrogative)';
}


}

/// @nodoc
abstract mixin class $AccentPhraseCopyWith<$Res>  {
  factory $AccentPhraseCopyWith(AccentPhrase value, $Res Function(AccentPhrase) _then) = _$AccentPhraseCopyWithImpl;
@useResult
$Res call({
 List<Mora> moras, int accent,@JsonKey(name: 'pause_mora') Mora? pauseMora,@JsonKey(name: 'is_interrogative') bool isInterrogative
});


$MoraCopyWith<$Res>? get pauseMora;

}
/// @nodoc
class _$AccentPhraseCopyWithImpl<$Res>
    implements $AccentPhraseCopyWith<$Res> {
  _$AccentPhraseCopyWithImpl(this._self, this._then);

  final AccentPhrase _self;
  final $Res Function(AccentPhrase) _then;

/// Create a copy of AccentPhrase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? moras = null,Object? accent = null,Object? pauseMora = freezed,Object? isInterrogative = null,}) {
  return _then(_self.copyWith(
moras: null == moras ? _self.moras : moras // ignore: cast_nullable_to_non_nullable
as List<Mora>,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as int,pauseMora: freezed == pauseMora ? _self.pauseMora : pauseMora // ignore: cast_nullable_to_non_nullable
as Mora?,isInterrogative: null == isInterrogative ? _self.isInterrogative : isInterrogative // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AccentPhrase
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoraCopyWith<$Res>? get pauseMora {
    if (_self.pauseMora == null) {
    return null;
  }

  return $MoraCopyWith<$Res>(_self.pauseMora!, (value) {
    return _then(_self.copyWith(pauseMora: value));
  });
}
}


/// Adds pattern-matching-related methods to [AccentPhrase].
extension AccentPhrasePatterns on AccentPhrase {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccentPhrase value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccentPhrase() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccentPhrase value)  $default,){
final _that = this;
switch (_that) {
case _AccentPhrase():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccentPhrase value)?  $default,){
final _that = this;
switch (_that) {
case _AccentPhrase() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Mora> moras,  int accent, @JsonKey(name: 'pause_mora')  Mora? pauseMora, @JsonKey(name: 'is_interrogative')  bool isInterrogative)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccentPhrase() when $default != null:
return $default(_that.moras,_that.accent,_that.pauseMora,_that.isInterrogative);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Mora> moras,  int accent, @JsonKey(name: 'pause_mora')  Mora? pauseMora, @JsonKey(name: 'is_interrogative')  bool isInterrogative)  $default,) {final _that = this;
switch (_that) {
case _AccentPhrase():
return $default(_that.moras,_that.accent,_that.pauseMora,_that.isInterrogative);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Mora> moras,  int accent, @JsonKey(name: 'pause_mora')  Mora? pauseMora, @JsonKey(name: 'is_interrogative')  bool isInterrogative)?  $default,) {final _that = this;
switch (_that) {
case _AccentPhrase() when $default != null:
return $default(_that.moras,_that.accent,_that.pauseMora,_that.isInterrogative);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccentPhrase with DiagnosticableTreeMixin implements AccentPhrase {
  const _AccentPhrase({required final  List<Mora> moras, required this.accent, @JsonKey(name: 'pause_mora') required this.pauseMora, @JsonKey(name: 'is_interrogative') required this.isInterrogative}): _moras = moras;
  factory _AccentPhrase.fromJson(Map<String, dynamic> json) => _$AccentPhraseFromJson(json);

 final  List<Mora> _moras;
@override List<Mora> get moras {
  if (_moras is EqualUnmodifiableListView) return _moras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_moras);
}

@override final  int accent;
@override@JsonKey(name: 'pause_mora') final  Mora? pauseMora;
@override@JsonKey(name: 'is_interrogative') final  bool isInterrogative;

/// Create a copy of AccentPhrase
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccentPhraseCopyWith<_AccentPhrase> get copyWith => __$AccentPhraseCopyWithImpl<_AccentPhrase>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccentPhraseToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AccentPhrase'))
    ..add(DiagnosticsProperty('moras', moras))..add(DiagnosticsProperty('accent', accent))..add(DiagnosticsProperty('pauseMora', pauseMora))..add(DiagnosticsProperty('isInterrogative', isInterrogative));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccentPhrase&&const DeepCollectionEquality().equals(other._moras, _moras)&&(identical(other.accent, accent) || other.accent == accent)&&(identical(other.pauseMora, pauseMora) || other.pauseMora == pauseMora)&&(identical(other.isInterrogative, isInterrogative) || other.isInterrogative == isInterrogative));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_moras),accent,pauseMora,isInterrogative);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AccentPhrase(moras: $moras, accent: $accent, pauseMora: $pauseMora, isInterrogative: $isInterrogative)';
}


}

/// @nodoc
abstract mixin class _$AccentPhraseCopyWith<$Res> implements $AccentPhraseCopyWith<$Res> {
  factory _$AccentPhraseCopyWith(_AccentPhrase value, $Res Function(_AccentPhrase) _then) = __$AccentPhraseCopyWithImpl;
@override @useResult
$Res call({
 List<Mora> moras, int accent,@JsonKey(name: 'pause_mora') Mora? pauseMora,@JsonKey(name: 'is_interrogative') bool isInterrogative
});


@override $MoraCopyWith<$Res>? get pauseMora;

}
/// @nodoc
class __$AccentPhraseCopyWithImpl<$Res>
    implements _$AccentPhraseCopyWith<$Res> {
  __$AccentPhraseCopyWithImpl(this._self, this._then);

  final _AccentPhrase _self;
  final $Res Function(_AccentPhrase) _then;

/// Create a copy of AccentPhrase
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? moras = null,Object? accent = null,Object? pauseMora = freezed,Object? isInterrogative = null,}) {
  return _then(_AccentPhrase(
moras: null == moras ? _self._moras : moras // ignore: cast_nullable_to_non_nullable
as List<Mora>,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as int,pauseMora: freezed == pauseMora ? _self.pauseMora : pauseMora // ignore: cast_nullable_to_non_nullable
as Mora?,isInterrogative: null == isInterrogative ? _self.isInterrogative : isInterrogative // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AccentPhrase
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoraCopyWith<$Res>? get pauseMora {
    if (_self.pauseMora == null) {
    return null;
  }

  return $MoraCopyWith<$Res>(_self.pauseMora!, (value) {
    return _then(_self.copyWith(pauseMora: value));
  });
}
}


/// @nodoc
mixin _$AudioQuery implements DiagnosticableTreeMixin {

@JsonKey(name: 'accent_phrases') List<AccentPhrase> get accentPhrases; double get speedScale; double get pitchScale; double get intonationScale; double get volumeScale; double get prePhonemeLength; double get postPhonemeLength; int get outputSamplingRate; bool get outputStereo; String get kana;
/// Create a copy of AudioQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioQueryCopyWith<AudioQuery> get copyWith => _$AudioQueryCopyWithImpl<AudioQuery>(this as AudioQuery, _$identity);

  /// Serializes this AudioQuery to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AudioQuery'))
    ..add(DiagnosticsProperty('accentPhrases', accentPhrases))..add(DiagnosticsProperty('speedScale', speedScale))..add(DiagnosticsProperty('pitchScale', pitchScale))..add(DiagnosticsProperty('intonationScale', intonationScale))..add(DiagnosticsProperty('volumeScale', volumeScale))..add(DiagnosticsProperty('prePhonemeLength', prePhonemeLength))..add(DiagnosticsProperty('postPhonemeLength', postPhonemeLength))..add(DiagnosticsProperty('outputSamplingRate', outputSamplingRate))..add(DiagnosticsProperty('outputStereo', outputStereo))..add(DiagnosticsProperty('kana', kana));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioQuery&&const DeepCollectionEquality().equals(other.accentPhrases, accentPhrases)&&(identical(other.speedScale, speedScale) || other.speedScale == speedScale)&&(identical(other.pitchScale, pitchScale) || other.pitchScale == pitchScale)&&(identical(other.intonationScale, intonationScale) || other.intonationScale == intonationScale)&&(identical(other.volumeScale, volumeScale) || other.volumeScale == volumeScale)&&(identical(other.prePhonemeLength, prePhonemeLength) || other.prePhonemeLength == prePhonemeLength)&&(identical(other.postPhonemeLength, postPhonemeLength) || other.postPhonemeLength == postPhonemeLength)&&(identical(other.outputSamplingRate, outputSamplingRate) || other.outputSamplingRate == outputSamplingRate)&&(identical(other.outputStereo, outputStereo) || other.outputStereo == outputStereo)&&(identical(other.kana, kana) || other.kana == kana));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(accentPhrases),speedScale,pitchScale,intonationScale,volumeScale,prePhonemeLength,postPhonemeLength,outputSamplingRate,outputStereo,kana);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AudioQuery(accentPhrases: $accentPhrases, speedScale: $speedScale, pitchScale: $pitchScale, intonationScale: $intonationScale, volumeScale: $volumeScale, prePhonemeLength: $prePhonemeLength, postPhonemeLength: $postPhonemeLength, outputSamplingRate: $outputSamplingRate, outputStereo: $outputStereo, kana: $kana)';
}


}

/// @nodoc
abstract mixin class $AudioQueryCopyWith<$Res>  {
  factory $AudioQueryCopyWith(AudioQuery value, $Res Function(AudioQuery) _then) = _$AudioQueryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'accent_phrases') List<AccentPhrase> accentPhrases, double speedScale, double pitchScale, double intonationScale, double volumeScale, double prePhonemeLength, double postPhonemeLength, int outputSamplingRate, bool outputStereo, String kana
});




}
/// @nodoc
class _$AudioQueryCopyWithImpl<$Res>
    implements $AudioQueryCopyWith<$Res> {
  _$AudioQueryCopyWithImpl(this._self, this._then);

  final AudioQuery _self;
  final $Res Function(AudioQuery) _then;

/// Create a copy of AudioQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accentPhrases = null,Object? speedScale = null,Object? pitchScale = null,Object? intonationScale = null,Object? volumeScale = null,Object? prePhonemeLength = null,Object? postPhonemeLength = null,Object? outputSamplingRate = null,Object? outputStereo = null,Object? kana = null,}) {
  return _then(_self.copyWith(
accentPhrases: null == accentPhrases ? _self.accentPhrases : accentPhrases // ignore: cast_nullable_to_non_nullable
as List<AccentPhrase>,speedScale: null == speedScale ? _self.speedScale : speedScale // ignore: cast_nullable_to_non_nullable
as double,pitchScale: null == pitchScale ? _self.pitchScale : pitchScale // ignore: cast_nullable_to_non_nullable
as double,intonationScale: null == intonationScale ? _self.intonationScale : intonationScale // ignore: cast_nullable_to_non_nullable
as double,volumeScale: null == volumeScale ? _self.volumeScale : volumeScale // ignore: cast_nullable_to_non_nullable
as double,prePhonemeLength: null == prePhonemeLength ? _self.prePhonemeLength : prePhonemeLength // ignore: cast_nullable_to_non_nullable
as double,postPhonemeLength: null == postPhonemeLength ? _self.postPhonemeLength : postPhonemeLength // ignore: cast_nullable_to_non_nullable
as double,outputSamplingRate: null == outputSamplingRate ? _self.outputSamplingRate : outputSamplingRate // ignore: cast_nullable_to_non_nullable
as int,outputStereo: null == outputStereo ? _self.outputStereo : outputStereo // ignore: cast_nullable_to_non_nullable
as bool,kana: null == kana ? _self.kana : kana // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AudioQuery].
extension AudioQueryPatterns on AudioQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioQuery() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioQuery value)  $default,){
final _that = this;
switch (_that) {
case _AudioQuery():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioQuery value)?  $default,){
final _that = this;
switch (_that) {
case _AudioQuery() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'accent_phrases')  List<AccentPhrase> accentPhrases,  double speedScale,  double pitchScale,  double intonationScale,  double volumeScale,  double prePhonemeLength,  double postPhonemeLength,  int outputSamplingRate,  bool outputStereo,  String kana)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioQuery() when $default != null:
return $default(_that.accentPhrases,_that.speedScale,_that.pitchScale,_that.intonationScale,_that.volumeScale,_that.prePhonemeLength,_that.postPhonemeLength,_that.outputSamplingRate,_that.outputStereo,_that.kana);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'accent_phrases')  List<AccentPhrase> accentPhrases,  double speedScale,  double pitchScale,  double intonationScale,  double volumeScale,  double prePhonemeLength,  double postPhonemeLength,  int outputSamplingRate,  bool outputStereo,  String kana)  $default,) {final _that = this;
switch (_that) {
case _AudioQuery():
return $default(_that.accentPhrases,_that.speedScale,_that.pitchScale,_that.intonationScale,_that.volumeScale,_that.prePhonemeLength,_that.postPhonemeLength,_that.outputSamplingRate,_that.outputStereo,_that.kana);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'accent_phrases')  List<AccentPhrase> accentPhrases,  double speedScale,  double pitchScale,  double intonationScale,  double volumeScale,  double prePhonemeLength,  double postPhonemeLength,  int outputSamplingRate,  bool outputStereo,  String kana)?  $default,) {final _that = this;
switch (_that) {
case _AudioQuery() when $default != null:
return $default(_that.accentPhrases,_that.speedScale,_that.pitchScale,_that.intonationScale,_that.volumeScale,_that.prePhonemeLength,_that.postPhonemeLength,_that.outputSamplingRate,_that.outputStereo,_that.kana);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AudioQuery with DiagnosticableTreeMixin implements AudioQuery {
  const _AudioQuery({@JsonKey(name: 'accent_phrases') required final  List<AccentPhrase> accentPhrases, required this.speedScale, required this.pitchScale, required this.intonationScale, required this.volumeScale, required this.prePhonemeLength, required this.postPhonemeLength, required this.outputSamplingRate, required this.outputStereo, required this.kana}): _accentPhrases = accentPhrases;
  factory _AudioQuery.fromJson(Map<String, dynamic> json) => _$AudioQueryFromJson(json);

 final  List<AccentPhrase> _accentPhrases;
@override@JsonKey(name: 'accent_phrases') List<AccentPhrase> get accentPhrases {
  if (_accentPhrases is EqualUnmodifiableListView) return _accentPhrases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accentPhrases);
}

@override final  double speedScale;
@override final  double pitchScale;
@override final  double intonationScale;
@override final  double volumeScale;
@override final  double prePhonemeLength;
@override final  double postPhonemeLength;
@override final  int outputSamplingRate;
@override final  bool outputStereo;
@override final  String kana;

/// Create a copy of AudioQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioQueryCopyWith<_AudioQuery> get copyWith => __$AudioQueryCopyWithImpl<_AudioQuery>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioQueryToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AudioQuery'))
    ..add(DiagnosticsProperty('accentPhrases', accentPhrases))..add(DiagnosticsProperty('speedScale', speedScale))..add(DiagnosticsProperty('pitchScale', pitchScale))..add(DiagnosticsProperty('intonationScale', intonationScale))..add(DiagnosticsProperty('volumeScale', volumeScale))..add(DiagnosticsProperty('prePhonemeLength', prePhonemeLength))..add(DiagnosticsProperty('postPhonemeLength', postPhonemeLength))..add(DiagnosticsProperty('outputSamplingRate', outputSamplingRate))..add(DiagnosticsProperty('outputStereo', outputStereo))..add(DiagnosticsProperty('kana', kana));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioQuery&&const DeepCollectionEquality().equals(other._accentPhrases, _accentPhrases)&&(identical(other.speedScale, speedScale) || other.speedScale == speedScale)&&(identical(other.pitchScale, pitchScale) || other.pitchScale == pitchScale)&&(identical(other.intonationScale, intonationScale) || other.intonationScale == intonationScale)&&(identical(other.volumeScale, volumeScale) || other.volumeScale == volumeScale)&&(identical(other.prePhonemeLength, prePhonemeLength) || other.prePhonemeLength == prePhonemeLength)&&(identical(other.postPhonemeLength, postPhonemeLength) || other.postPhonemeLength == postPhonemeLength)&&(identical(other.outputSamplingRate, outputSamplingRate) || other.outputSamplingRate == outputSamplingRate)&&(identical(other.outputStereo, outputStereo) || other.outputStereo == outputStereo)&&(identical(other.kana, kana) || other.kana == kana));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_accentPhrases),speedScale,pitchScale,intonationScale,volumeScale,prePhonemeLength,postPhonemeLength,outputSamplingRate,outputStereo,kana);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AudioQuery(accentPhrases: $accentPhrases, speedScale: $speedScale, pitchScale: $pitchScale, intonationScale: $intonationScale, volumeScale: $volumeScale, prePhonemeLength: $prePhonemeLength, postPhonemeLength: $postPhonemeLength, outputSamplingRate: $outputSamplingRate, outputStereo: $outputStereo, kana: $kana)';
}


}

/// @nodoc
abstract mixin class _$AudioQueryCopyWith<$Res> implements $AudioQueryCopyWith<$Res> {
  factory _$AudioQueryCopyWith(_AudioQuery value, $Res Function(_AudioQuery) _then) = __$AudioQueryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'accent_phrases') List<AccentPhrase> accentPhrases, double speedScale, double pitchScale, double intonationScale, double volumeScale, double prePhonemeLength, double postPhonemeLength, int outputSamplingRate, bool outputStereo, String kana
});




}
/// @nodoc
class __$AudioQueryCopyWithImpl<$Res>
    implements _$AudioQueryCopyWith<$Res> {
  __$AudioQueryCopyWithImpl(this._self, this._then);

  final _AudioQuery _self;
  final $Res Function(_AudioQuery) _then;

/// Create a copy of AudioQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accentPhrases = null,Object? speedScale = null,Object? pitchScale = null,Object? intonationScale = null,Object? volumeScale = null,Object? prePhonemeLength = null,Object? postPhonemeLength = null,Object? outputSamplingRate = null,Object? outputStereo = null,Object? kana = null,}) {
  return _then(_AudioQuery(
accentPhrases: null == accentPhrases ? _self._accentPhrases : accentPhrases // ignore: cast_nullable_to_non_nullable
as List<AccentPhrase>,speedScale: null == speedScale ? _self.speedScale : speedScale // ignore: cast_nullable_to_non_nullable
as double,pitchScale: null == pitchScale ? _self.pitchScale : pitchScale // ignore: cast_nullable_to_non_nullable
as double,intonationScale: null == intonationScale ? _self.intonationScale : intonationScale // ignore: cast_nullable_to_non_nullable
as double,volumeScale: null == volumeScale ? _self.volumeScale : volumeScale // ignore: cast_nullable_to_non_nullable
as double,prePhonemeLength: null == prePhonemeLength ? _self.prePhonemeLength : prePhonemeLength // ignore: cast_nullable_to_non_nullable
as double,postPhonemeLength: null == postPhonemeLength ? _self.postPhonemeLength : postPhonemeLength // ignore: cast_nullable_to_non_nullable
as double,outputSamplingRate: null == outputSamplingRate ? _self.outputSamplingRate : outputSamplingRate // ignore: cast_nullable_to_non_nullable
as int,outputStereo: null == outputStereo ? _self.outputStereo : outputStereo // ignore: cast_nullable_to_non_nullable
as bool,kana: null == kana ? _self.kana : kana // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
