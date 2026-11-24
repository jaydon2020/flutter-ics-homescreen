// This is a generated file - do not edit.
//
// Generated from radio.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'radio.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'radio.pbenum.dart';

class GetFrequencyRequest extends $pb.GeneratedMessage {
  factory GetFrequencyRequest() => GetFrequencyRequest._();

  GetFrequencyRequest._();

  factory GetFrequencyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFrequencyRequest()..mergeFromBuffer(data, registry);
  factory GetFrequencyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFrequencyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFrequencyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetFrequencyRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFrequencyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFrequencyRequest copyWith(void Function(GetFrequencyRequest) updates) =>
      super.copyWith((message) => updates(message as GetFrequencyRequest))
          as GetFrequencyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetFrequencyRequest() / GetFrequencyRequest.new instead')
  static GetFrequencyRequest create() => GetFrequencyRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetFrequencyRequest._();
  @$core.override
  GetFrequencyRequest createEmptyInstance() => GetFrequencyRequest._();
  @$core.pragma('dart2js:noInline')
  static GetFrequencyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFrequencyRequest>(
          GetFrequencyRequest.$_createMessage);
  static GetFrequencyRequest? _defaultInstance;
}

class GetFrequencyResponse extends $pb.GeneratedMessage {
  factory GetFrequencyResponse({
    $core.int? frequency,
  }) {
    final result = GetFrequencyResponse._();
    if (frequency != null) result.frequency = frequency;
    return result;
  }

  GetFrequencyResponse._();

  factory GetFrequencyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFrequencyResponse()..mergeFromBuffer(data, registry);
  factory GetFrequencyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFrequencyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFrequencyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetFrequencyResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'frequency', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFrequencyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFrequencyResponse copyWith(void Function(GetFrequencyResponse) updates) =>
      super.copyWith((message) => updates(message as GetFrequencyResponse))
          as GetFrequencyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetFrequencyResponse() / GetFrequencyResponse.new instead')
  static GetFrequencyResponse create() => GetFrequencyResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetFrequencyResponse._();
  @$core.override
  GetFrequencyResponse createEmptyInstance() => GetFrequencyResponse._();
  @$core.pragma('dart2js:noInline')
  static GetFrequencyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFrequencyResponse>(
          GetFrequencyResponse.$_createMessage);
  static GetFrequencyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get frequency => $_getIZ(0);
  @$pb.TagNumber(1)
  set frequency($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrequency() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrequency() => $_clearField(1);
}

class SetFrequencyRequest extends $pb.GeneratedMessage {
  factory SetFrequencyRequest({
    $core.int? frequency,
  }) {
    final result = SetFrequencyRequest._();
    if (frequency != null) result.frequency = frequency;
    return result;
  }

  SetFrequencyRequest._();

  factory SetFrequencyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFrequencyRequest()..mergeFromBuffer(data, registry);
  factory SetFrequencyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFrequencyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetFrequencyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetFrequencyRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'frequency', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFrequencyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFrequencyRequest copyWith(void Function(SetFrequencyRequest) updates) =>
      super.copyWith((message) => updates(message as SetFrequencyRequest))
          as SetFrequencyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SetFrequencyRequest() / SetFrequencyRequest.new instead')
  static SetFrequencyRequest create() => SetFrequencyRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetFrequencyRequest._();
  @$core.override
  SetFrequencyRequest createEmptyInstance() => SetFrequencyRequest._();
  @$core.pragma('dart2js:noInline')
  static SetFrequencyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetFrequencyRequest>(
          SetFrequencyRequest.$_createMessage);
  static SetFrequencyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get frequency => $_getIZ(0);
  @$pb.TagNumber(1)
  set frequency($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrequency() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrequency() => $_clearField(1);
}

class SetFrequencyResponse extends $pb.GeneratedMessage {
  factory SetFrequencyResponse({
    $core.int? frequency,
  }) {
    final result = SetFrequencyResponse._();
    if (frequency != null) result.frequency = frequency;
    return result;
  }

  SetFrequencyResponse._();

  factory SetFrequencyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFrequencyResponse()..mergeFromBuffer(data, registry);
  factory SetFrequencyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFrequencyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetFrequencyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetFrequencyResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'frequency', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFrequencyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFrequencyResponse copyWith(void Function(SetFrequencyResponse) updates) =>
      super.copyWith((message) => updates(message as SetFrequencyResponse))
          as SetFrequencyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetFrequencyResponse() / SetFrequencyResponse.new instead')
  static SetFrequencyResponse create() => SetFrequencyResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetFrequencyResponse._();
  @$core.override
  SetFrequencyResponse createEmptyInstance() => SetFrequencyResponse._();
  @$core.pragma('dart2js:noInline')
  static SetFrequencyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetFrequencyResponse>(
          SetFrequencyResponse.$_createMessage);
  static SetFrequencyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get frequency => $_getIZ(0);
  @$pb.TagNumber(1)
  set frequency($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrequency() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrequency() => $_clearField(1);
}

class GetBandRequest extends $pb.GeneratedMessage {
  factory GetBandRequest() => GetBandRequest._();

  GetBandRequest._();

  factory GetBandRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandRequest()..mergeFromBuffer(data, registry);
  factory GetBandRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBandRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetBandRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandRequest copyWith(void Function(GetBandRequest) updates) =>
      super.copyWith((message) => updates(message as GetBandRequest))
          as GetBandRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetBandRequest() / GetBandRequest.new instead')
  static GetBandRequest create() => GetBandRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetBandRequest._();
  @$core.override
  GetBandRequest createEmptyInstance() => GetBandRequest._();
  @$core.pragma('dart2js:noInline')
  static GetBandRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetBandRequest>(
          GetBandRequest.$_createMessage);
  static GetBandRequest? _defaultInstance;
}

class GetBandResponse extends $pb.GeneratedMessage {
  factory GetBandResponse({
    Band? band,
  }) {
    final result = GetBandResponse._();
    if (band != null) result.band = band;
    return result;
  }

  GetBandResponse._();

  factory GetBandResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandResponse()..mergeFromBuffer(data, registry);
  factory GetBandResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBandResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetBandResponse.$_createMessage)
    ..aE<Band>(1, _omitFieldNames ? '' : 'band', enumValues: Band.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandResponse copyWith(void Function(GetBandResponse) updates) =>
      super.copyWith((message) => updates(message as GetBandResponse))
          as GetBandResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetBandResponse() / GetBandResponse.new instead')
  static GetBandResponse create() => GetBandResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetBandResponse._();
  @$core.override
  GetBandResponse createEmptyInstance() => GetBandResponse._();
  @$core.pragma('dart2js:noInline')
  static GetBandResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetBandResponse>(
          GetBandResponse.$_createMessage);
  static GetBandResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Band get band => $_getN(0);
  @$pb.TagNumber(1)
  set band(Band value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBand() => $_has(0);
  @$pb.TagNumber(1)
  void clearBand() => $_clearField(1);
}

class SetBandRequest extends $pb.GeneratedMessage {
  factory SetBandRequest({
    Band? band,
  }) {
    final result = SetBandRequest._();
    if (band != null) result.band = band;
    return result;
  }

  SetBandRequest._();

  factory SetBandRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetBandRequest()..mergeFromBuffer(data, registry);
  factory SetBandRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetBandRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetBandRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetBandRequest.$_createMessage)
    ..aE<Band>(1, _omitFieldNames ? '' : 'band', enumValues: Band.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetBandRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetBandRequest copyWith(void Function(SetBandRequest) updates) =>
      super.copyWith((message) => updates(message as SetBandRequest))
          as SetBandRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetBandRequest() / SetBandRequest.new instead')
  static SetBandRequest create() => SetBandRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetBandRequest._();
  @$core.override
  SetBandRequest createEmptyInstance() => SetBandRequest._();
  @$core.pragma('dart2js:noInline')
  static SetBandRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetBandRequest>(
          SetBandRequest.$_createMessage);
  static SetBandRequest? _defaultInstance;

  @$pb.TagNumber(1)
  Band get band => $_getN(0);
  @$pb.TagNumber(1)
  set band(Band value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBand() => $_has(0);
  @$pb.TagNumber(1)
  void clearBand() => $_clearField(1);
}

class SetBandResponse extends $pb.GeneratedMessage {
  factory SetBandResponse({
    Band? band,
  }) {
    final result = SetBandResponse._();
    if (band != null) result.band = band;
    return result;
  }

  SetBandResponse._();

  factory SetBandResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetBandResponse()..mergeFromBuffer(data, registry);
  factory SetBandResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetBandResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetBandResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetBandResponse.$_createMessage)
    ..aE<Band>(1, _omitFieldNames ? '' : 'band', enumValues: Band.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetBandResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetBandResponse copyWith(void Function(SetBandResponse) updates) =>
      super.copyWith((message) => updates(message as SetBandResponse))
          as SetBandResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetBandResponse() / SetBandResponse.new instead')
  static SetBandResponse create() => SetBandResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetBandResponse._();
  @$core.override
  SetBandResponse createEmptyInstance() => SetBandResponse._();
  @$core.pragma('dart2js:noInline')
  static SetBandResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetBandResponse>(
          SetBandResponse.$_createMessage);
  static SetBandResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Band get band => $_getN(0);
  @$pb.TagNumber(1)
  set band(Band value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBand() => $_has(0);
  @$pb.TagNumber(1)
  void clearBand() => $_clearField(1);
}

class GetBandSupportedRequest extends $pb.GeneratedMessage {
  factory GetBandSupportedRequest({
    Band? band,
  }) {
    final result = GetBandSupportedRequest._();
    if (band != null) result.band = band;
    return result;
  }

  GetBandSupportedRequest._();

  factory GetBandSupportedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandSupportedRequest()..mergeFromBuffer(data, registry);
  factory GetBandSupportedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandSupportedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBandSupportedRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetBandSupportedRequest.$_createMessage)
    ..aE<Band>(1, _omitFieldNames ? '' : 'band', enumValues: Band.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandSupportedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandSupportedRequest copyWith(
          void Function(GetBandSupportedRequest) updates) =>
      super.copyWith((message) => updates(message as GetBandSupportedRequest))
          as GetBandSupportedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBandSupportedRequest() / GetBandSupportedRequest.new instead')
  static GetBandSupportedRequest create() => GetBandSupportedRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetBandSupportedRequest._();
  @$core.override
  GetBandSupportedRequest createEmptyInstance() => GetBandSupportedRequest._();
  @$core.pragma('dart2js:noInline')
  static GetBandSupportedRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBandSupportedRequest>(
          GetBandSupportedRequest.$_createMessage);
  static GetBandSupportedRequest? _defaultInstance;

  @$pb.TagNumber(1)
  Band get band => $_getN(0);
  @$pb.TagNumber(1)
  set band(Band value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBand() => $_has(0);
  @$pb.TagNumber(1)
  void clearBand() => $_clearField(1);
}

class GetBandSupportedResponse extends $pb.GeneratedMessage {
  factory GetBandSupportedResponse({
    $core.bool? supported,
  }) {
    final result = GetBandSupportedResponse._();
    if (supported != null) result.supported = supported;
    return result;
  }

  GetBandSupportedResponse._();

  factory GetBandSupportedResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandSupportedResponse()..mergeFromBuffer(data, registry);
  factory GetBandSupportedResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandSupportedResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBandSupportedResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetBandSupportedResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'supported')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandSupportedResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandSupportedResponse copyWith(
          void Function(GetBandSupportedResponse) updates) =>
      super.copyWith((message) => updates(message as GetBandSupportedResponse))
          as GetBandSupportedResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBandSupportedResponse() / GetBandSupportedResponse.new instead')
  static GetBandSupportedResponse create() => GetBandSupportedResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetBandSupportedResponse._();
  @$core.override
  GetBandSupportedResponse createEmptyInstance() =>
      GetBandSupportedResponse._();
  @$core.pragma('dart2js:noInline')
  static GetBandSupportedResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBandSupportedResponse>(
          GetBandSupportedResponse.$_createMessage);
  static GetBandSupportedResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get supported => $_getBF(0);
  @$pb.TagNumber(1)
  set supported($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSupported() => $_has(0);
  @$pb.TagNumber(1)
  void clearSupported() => $_clearField(1);
}

class GetBandParametersRequest extends $pb.GeneratedMessage {
  factory GetBandParametersRequest({
    Band? band,
  }) {
    final result = GetBandParametersRequest._();
    if (band != null) result.band = band;
    return result;
  }

  GetBandParametersRequest._();

  factory GetBandParametersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandParametersRequest()..mergeFromBuffer(data, registry);
  factory GetBandParametersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandParametersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBandParametersRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetBandParametersRequest.$_createMessage)
    ..aE<Band>(1, _omitFieldNames ? '' : 'band', enumValues: Band.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandParametersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandParametersRequest copyWith(
          void Function(GetBandParametersRequest) updates) =>
      super.copyWith((message) => updates(message as GetBandParametersRequest))
          as GetBandParametersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBandParametersRequest() / GetBandParametersRequest.new instead')
  static GetBandParametersRequest create() => GetBandParametersRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetBandParametersRequest._();
  @$core.override
  GetBandParametersRequest createEmptyInstance() =>
      GetBandParametersRequest._();
  @$core.pragma('dart2js:noInline')
  static GetBandParametersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBandParametersRequest>(
          GetBandParametersRequest.$_createMessage);
  static GetBandParametersRequest? _defaultInstance;

  @$pb.TagNumber(1)
  Band get band => $_getN(0);
  @$pb.TagNumber(1)
  set band(Band value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBand() => $_has(0);
  @$pb.TagNumber(1)
  void clearBand() => $_clearField(1);
}

class GetBandParametersResponse extends $pb.GeneratedMessage {
  factory GetBandParametersResponse({
    $core.int? min,
    $core.int? max,
    $core.int? step,
  }) {
    final result = GetBandParametersResponse._();
    if (min != null) result.min = min;
    if (max != null) result.max = max;
    if (step != null) result.step = step;
    return result;
  }

  GetBandParametersResponse._();

  factory GetBandParametersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandParametersResponse()..mergeFromBuffer(data, registry);
  factory GetBandParametersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBandParametersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBandParametersResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetBandParametersResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'min', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'max', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'step', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandParametersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBandParametersResponse copyWith(
          void Function(GetBandParametersResponse) updates) =>
      super.copyWith((message) => updates(message as GetBandParametersResponse))
          as GetBandParametersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBandParametersResponse() / GetBandParametersResponse.new instead')
  static GetBandParametersResponse create() => GetBandParametersResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetBandParametersResponse._();
  @$core.override
  GetBandParametersResponse createEmptyInstance() =>
      GetBandParametersResponse._();
  @$core.pragma('dart2js:noInline')
  static GetBandParametersResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBandParametersResponse>(
          GetBandParametersResponse.$_createMessage);
  static GetBandParametersResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get min => $_getIZ(0);
  @$pb.TagNumber(1)
  set min($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMin() => $_has(0);
  @$pb.TagNumber(1)
  void clearMin() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get max => $_getIZ(1);
  @$pb.TagNumber(2)
  set max($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMax() => $_has(1);
  @$pb.TagNumber(2)
  void clearMax() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get step => $_getIZ(2);
  @$pb.TagNumber(3)
  set step($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStep() => $_has(2);
  @$pb.TagNumber(3)
  void clearStep() => $_clearField(3);
}

class GetStereoModeRequest extends $pb.GeneratedMessage {
  factory GetStereoModeRequest() => GetStereoModeRequest._();

  GetStereoModeRequest._();

  factory GetStereoModeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStereoModeRequest()..mergeFromBuffer(data, registry);
  factory GetStereoModeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStereoModeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStereoModeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetStereoModeRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStereoModeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStereoModeRequest copyWith(void Function(GetStereoModeRequest) updates) =>
      super.copyWith((message) => updates(message as GetStereoModeRequest))
          as GetStereoModeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetStereoModeRequest() / GetStereoModeRequest.new instead')
  static GetStereoModeRequest create() => GetStereoModeRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetStereoModeRequest._();
  @$core.override
  GetStereoModeRequest createEmptyInstance() => GetStereoModeRequest._();
  @$core.pragma('dart2js:noInline')
  static GetStereoModeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetStereoModeRequest>(
          GetStereoModeRequest.$_createMessage);
  static GetStereoModeRequest? _defaultInstance;
}

class GetStereoModeResponse extends $pb.GeneratedMessage {
  factory GetStereoModeResponse({
    StereoMode? mode,
  }) {
    final result = GetStereoModeResponse._();
    if (mode != null) result.mode = mode;
    return result;
  }

  GetStereoModeResponse._();

  factory GetStereoModeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStereoModeResponse()..mergeFromBuffer(data, registry);
  factory GetStereoModeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStereoModeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStereoModeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetStereoModeResponse.$_createMessage)
    ..aE<StereoMode>(1, _omitFieldNames ? '' : 'mode',
        enumValues: StereoMode.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStereoModeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStereoModeResponse copyWith(
          void Function(GetStereoModeResponse) updates) =>
      super.copyWith((message) => updates(message as GetStereoModeResponse))
          as GetStereoModeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetStereoModeResponse() / GetStereoModeResponse.new instead')
  static GetStereoModeResponse create() => GetStereoModeResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetStereoModeResponse._();
  @$core.override
  GetStereoModeResponse createEmptyInstance() => GetStereoModeResponse._();
  @$core.pragma('dart2js:noInline')
  static GetStereoModeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetStereoModeResponse>(
          GetStereoModeResponse.$_createMessage);
  static GetStereoModeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  StereoMode get mode => $_getN(0);
  @$pb.TagNumber(1)
  set mode(StereoMode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);
}

class SetStereoModeRequest extends $pb.GeneratedMessage {
  factory SetStereoModeRequest({
    StereoMode? mode,
  }) {
    final result = SetStereoModeRequest._();
    if (mode != null) result.mode = mode;
    return result;
  }

  SetStereoModeRequest._();

  factory SetStereoModeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetStereoModeRequest()..mergeFromBuffer(data, registry);
  factory SetStereoModeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetStereoModeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetStereoModeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetStereoModeRequest.$_createMessage)
    ..aE<StereoMode>(1, _omitFieldNames ? '' : 'mode',
        enumValues: StereoMode.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetStereoModeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetStereoModeRequest copyWith(void Function(SetStereoModeRequest) updates) =>
      super.copyWith((message) => updates(message as SetStereoModeRequest))
          as SetStereoModeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetStereoModeRequest() / SetStereoModeRequest.new instead')
  static SetStereoModeRequest create() => SetStereoModeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetStereoModeRequest._();
  @$core.override
  SetStereoModeRequest createEmptyInstance() => SetStereoModeRequest._();
  @$core.pragma('dart2js:noInline')
  static SetStereoModeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetStereoModeRequest>(
          SetStereoModeRequest.$_createMessage);
  static SetStereoModeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  StereoMode get mode => $_getN(0);
  @$pb.TagNumber(1)
  set mode(StereoMode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);
}

class SetStereoModeResponse extends $pb.GeneratedMessage {
  factory SetStereoModeResponse({
    StereoMode? mode,
  }) {
    final result = SetStereoModeResponse._();
    if (mode != null) result.mode = mode;
    return result;
  }

  SetStereoModeResponse._();

  factory SetStereoModeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetStereoModeResponse()..mergeFromBuffer(data, registry);
  factory SetStereoModeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetStereoModeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetStereoModeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetStereoModeResponse.$_createMessage)
    ..aE<StereoMode>(1, _omitFieldNames ? '' : 'mode',
        enumValues: StereoMode.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetStereoModeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetStereoModeResponse copyWith(
          void Function(SetStereoModeResponse) updates) =>
      super.copyWith((message) => updates(message as SetStereoModeResponse))
          as SetStereoModeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetStereoModeResponse() / SetStereoModeResponse.new instead')
  static SetStereoModeResponse create() => SetStereoModeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetStereoModeResponse._();
  @$core.override
  SetStereoModeResponse createEmptyInstance() => SetStereoModeResponse._();
  @$core.pragma('dart2js:noInline')
  static SetStereoModeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetStereoModeResponse>(
          SetStereoModeResponse.$_createMessage);
  static SetStereoModeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  StereoMode get mode => $_getN(0);
  @$pb.TagNumber(1)
  set mode(StereoMode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);
}

class StartRequest extends $pb.GeneratedMessage {
  factory StartRequest() => StartRequest._();

  StartRequest._();

  factory StartRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRequest()..mergeFromBuffer(data, registry);
  factory StartRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: StartRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRequest copyWith(void Function(StartRequest) updates) =>
      super.copyWith((message) => updates(message as StartRequest))
          as StartRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StartRequest() / StartRequest.new instead')
  static StartRequest create() => StartRequest._();
  static $pb.GeneratedMessage $_createMessage() => StartRequest._();
  @$core.override
  StartRequest createEmptyInstance() => StartRequest._();
  @$core.pragma('dart2js:noInline')
  static StartRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StartRequest>(
          StartRequest.$_createMessage);
  static StartRequest? _defaultInstance;
}

class StartResponse extends $pb.GeneratedMessage {
  factory StartResponse() => StartResponse._();

  StartResponse._();

  factory StartResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartResponse()..mergeFromBuffer(data, registry);
  factory StartResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: StartResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartResponse copyWith(void Function(StartResponse) updates) =>
      super.copyWith((message) => updates(message as StartResponse))
          as StartResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StartResponse() / StartResponse.new instead')
  static StartResponse create() => StartResponse._();
  static $pb.GeneratedMessage $_createMessage() => StartResponse._();
  @$core.override
  StartResponse createEmptyInstance() => StartResponse._();
  @$core.pragma('dart2js:noInline')
  static StartResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StartResponse>(
          StartResponse.$_createMessage);
  static StartResponse? _defaultInstance;
}

class StopRequest extends $pb.GeneratedMessage {
  factory StopRequest() => StopRequest._();

  StopRequest._();

  factory StopRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopRequest()..mergeFromBuffer(data, registry);
  factory StopRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StopRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: StopRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopRequest copyWith(void Function(StopRequest) updates) =>
      super.copyWith((message) => updates(message as StopRequest))
          as StopRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StopRequest() / StopRequest.new instead')
  static StopRequest create() => StopRequest._();
  static $pb.GeneratedMessage $_createMessage() => StopRequest._();
  @$core.override
  StopRequest createEmptyInstance() => StopRequest._();
  @$core.pragma('dart2js:noInline')
  static StopRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StopRequest>(
          StopRequest.$_createMessage);
  static StopRequest? _defaultInstance;
}

class StopResponse extends $pb.GeneratedMessage {
  factory StopResponse() => StopResponse._();

  StopResponse._();

  factory StopResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopResponse()..mergeFromBuffer(data, registry);
  factory StopResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StopResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: StopResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopResponse copyWith(void Function(StopResponse) updates) =>
      super.copyWith((message) => updates(message as StopResponse))
          as StopResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StopResponse() / StopResponse.new instead')
  static StopResponse create() => StopResponse._();
  static $pb.GeneratedMessage $_createMessage() => StopResponse._();
  @$core.override
  StopResponse createEmptyInstance() => StopResponse._();
  @$core.pragma('dart2js:noInline')
  static StopResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StopResponse>(
          StopResponse.$_createMessage);
  static StopResponse? _defaultInstance;
}

class ScanStartRequest extends $pb.GeneratedMessage {
  factory ScanStartRequest({
    ScanDirection? direction,
  }) {
    final result = ScanStartRequest._();
    if (direction != null) result.direction = direction;
    return result;
  }

  ScanStartRequest._();

  factory ScanStartRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStartRequest()..mergeFromBuffer(data, registry);
  factory ScanStartRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStartRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScanStartRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: ScanStartRequest.$_createMessage)
    ..aE<ScanDirection>(1, _omitFieldNames ? '' : 'direction',
        enumValues: ScanDirection.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStartRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStartRequest copyWith(void Function(ScanStartRequest) updates) =>
      super.copyWith((message) => updates(message as ScanStartRequest))
          as ScanStartRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ScanStartRequest() / ScanStartRequest.new instead')
  static ScanStartRequest create() => ScanStartRequest._();
  static $pb.GeneratedMessage $_createMessage() => ScanStartRequest._();
  @$core.override
  ScanStartRequest createEmptyInstance() => ScanStartRequest._();
  @$core.pragma('dart2js:noInline')
  static ScanStartRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ScanStartRequest>(
          ScanStartRequest.$_createMessage);
  static ScanStartRequest? _defaultInstance;

  @$pb.TagNumber(1)
  ScanDirection get direction => $_getN(0);
  @$pb.TagNumber(1)
  set direction(ScanDirection value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDirection() => $_has(0);
  @$pb.TagNumber(1)
  void clearDirection() => $_clearField(1);
}

class ScanStartResponse extends $pb.GeneratedMessage {
  factory ScanStartResponse() => ScanStartResponse._();

  ScanStartResponse._();

  factory ScanStartResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStartResponse()..mergeFromBuffer(data, registry);
  factory ScanStartResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStartResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScanStartResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: ScanStartResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStartResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStartResponse copyWith(void Function(ScanStartResponse) updates) =>
      super.copyWith((message) => updates(message as ScanStartResponse))
          as ScanStartResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ScanStartResponse() / ScanStartResponse.new instead')
  static ScanStartResponse create() => ScanStartResponse._();
  static $pb.GeneratedMessage $_createMessage() => ScanStartResponse._();
  @$core.override
  ScanStartResponse createEmptyInstance() => ScanStartResponse._();
  @$core.pragma('dart2js:noInline')
  static ScanStartResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ScanStartResponse>(
          ScanStartResponse.$_createMessage);
  static ScanStartResponse? _defaultInstance;
}

class ScanStopRequest extends $pb.GeneratedMessage {
  factory ScanStopRequest() => ScanStopRequest._();

  ScanStopRequest._();

  factory ScanStopRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStopRequest()..mergeFromBuffer(data, registry);
  factory ScanStopRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStopRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScanStopRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: ScanStopRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStopRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStopRequest copyWith(void Function(ScanStopRequest) updates) =>
      super.copyWith((message) => updates(message as ScanStopRequest))
          as ScanStopRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ScanStopRequest() / ScanStopRequest.new instead')
  static ScanStopRequest create() => ScanStopRequest._();
  static $pb.GeneratedMessage $_createMessage() => ScanStopRequest._();
  @$core.override
  ScanStopRequest createEmptyInstance() => ScanStopRequest._();
  @$core.pragma('dart2js:noInline')
  static ScanStopRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ScanStopRequest>(
          ScanStopRequest.$_createMessage);
  static ScanStopRequest? _defaultInstance;
}

class ScanStopResponse extends $pb.GeneratedMessage {
  factory ScanStopResponse() => ScanStopResponse._();

  ScanStopResponse._();

  factory ScanStopResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStopResponse()..mergeFromBuffer(data, registry);
  factory ScanStopResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStopResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScanStopResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: ScanStopResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStopResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStopResponse copyWith(void Function(ScanStopResponse) updates) =>
      super.copyWith((message) => updates(message as ScanStopResponse))
          as ScanStopResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ScanStopResponse() / ScanStopResponse.new instead')
  static ScanStopResponse create() => ScanStopResponse._();
  static $pb.GeneratedMessage $_createMessage() => ScanStopResponse._();
  @$core.override
  ScanStopResponse createEmptyInstance() => ScanStopResponse._();
  @$core.pragma('dart2js:noInline')
  static ScanStopResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ScanStopResponse>(
          ScanStopResponse.$_createMessage);
  static ScanStopResponse? _defaultInstance;
}

class GetRDSRequest extends $pb.GeneratedMessage {
  factory GetRDSRequest() => GetRDSRequest._();

  GetRDSRequest._();

  factory GetRDSRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRDSRequest()..mergeFromBuffer(data, registry);
  factory GetRDSRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRDSRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRDSRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetRDSRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRDSRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRDSRequest copyWith(void Function(GetRDSRequest) updates) =>
      super.copyWith((message) => updates(message as GetRDSRequest))
          as GetRDSRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetRDSRequest() / GetRDSRequest.new instead')
  static GetRDSRequest create() => GetRDSRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetRDSRequest._();
  @$core.override
  GetRDSRequest createEmptyInstance() => GetRDSRequest._();
  @$core.pragma('dart2js:noInline')
  static GetRDSRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetRDSRequest>(
          GetRDSRequest.$_createMessage);
  static GetRDSRequest? _defaultInstance;
}

/// NOTE: This is a placeholder and will be revised!
class GetRDSResponse extends $pb.GeneratedMessage {
  factory GetRDSResponse({
    $core.String? name,
    $core.String? radioText,
    $core.String? alternatives,
    $core.String? minute,
    $core.String? hour,
    $core.String? day,
    $core.String? month,
    $core.String? year,
    $core.String? pi,
    $core.String? pty,
    $core.String? ta,
    $core.String? tp,
    $core.String? ms,
  }) {
    final result = GetRDSResponse._();
    if (name != null) result.name = name;
    if (radioText != null) result.radioText = radioText;
    if (alternatives != null) result.alternatives = alternatives;
    if (minute != null) result.minute = minute;
    if (hour != null) result.hour = hour;
    if (day != null) result.day = day;
    if (month != null) result.month = month;
    if (year != null) result.year = year;
    if (pi != null) result.pi = pi;
    if (pty != null) result.pty = pty;
    if (ta != null) result.ta = ta;
    if (tp != null) result.tp = tp;
    if (ms != null) result.ms = ms;
    return result;
  }

  GetRDSResponse._();

  factory GetRDSResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRDSResponse()..mergeFromBuffer(data, registry);
  factory GetRDSResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRDSResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRDSResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetRDSResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'radioText')
    ..aOS(3, _omitFieldNames ? '' : 'alternatives')
    ..aOS(4, _omitFieldNames ? '' : 'minute')
    ..aOS(5, _omitFieldNames ? '' : 'hour')
    ..aOS(6, _omitFieldNames ? '' : 'day')
    ..aOS(7, _omitFieldNames ? '' : 'month')
    ..aOS(8, _omitFieldNames ? '' : 'year')
    ..aOS(9, _omitFieldNames ? '' : 'pi')
    ..aOS(10, _omitFieldNames ? '' : 'pty')
    ..aOS(11, _omitFieldNames ? '' : 'ta')
    ..aOS(12, _omitFieldNames ? '' : 'tp')
    ..aOS(13, _omitFieldNames ? '' : 'ms')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRDSResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRDSResponse copyWith(void Function(GetRDSResponse) updates) =>
      super.copyWith((message) => updates(message as GetRDSResponse))
          as GetRDSResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetRDSResponse() / GetRDSResponse.new instead')
  static GetRDSResponse create() => GetRDSResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetRDSResponse._();
  @$core.override
  GetRDSResponse createEmptyInstance() => GetRDSResponse._();
  @$core.pragma('dart2js:noInline')
  static GetRDSResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetRDSResponse>(
          GetRDSResponse.$_createMessage);
  static GetRDSResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get radioText => $_getSZ(1);
  @$pb.TagNumber(2)
  set radioText($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRadioText() => $_has(1);
  @$pb.TagNumber(2)
  void clearRadioText() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get alternatives => $_getSZ(2);
  @$pb.TagNumber(3)
  set alternatives($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAlternatives() => $_has(2);
  @$pb.TagNumber(3)
  void clearAlternatives() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get minute => $_getSZ(3);
  @$pb.TagNumber(4)
  set minute($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinute() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinute() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get hour => $_getSZ(4);
  @$pb.TagNumber(5)
  set hour($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHour() => $_has(4);
  @$pb.TagNumber(5)
  void clearHour() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get day => $_getSZ(5);
  @$pb.TagNumber(6)
  set day($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDay() => $_has(5);
  @$pb.TagNumber(6)
  void clearDay() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get month => $_getSZ(6);
  @$pb.TagNumber(7)
  set month($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMonth() => $_has(6);
  @$pb.TagNumber(7)
  void clearMonth() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get year => $_getSZ(7);
  @$pb.TagNumber(8)
  set year($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasYear() => $_has(7);
  @$pb.TagNumber(8)
  void clearYear() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get pi => $_getSZ(8);
  @$pb.TagNumber(9)
  set pi($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPi() => $_has(8);
  @$pb.TagNumber(9)
  void clearPi() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get pty => $_getSZ(9);
  @$pb.TagNumber(10)
  set pty($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPty() => $_has(9);
  @$pb.TagNumber(10)
  void clearPty() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get ta => $_getSZ(10);
  @$pb.TagNumber(11)
  set ta($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTa() => $_has(10);
  @$pb.TagNumber(11)
  void clearTa() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get tp => $_getSZ(11);
  @$pb.TagNumber(12)
  set tp($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTp() => $_has(11);
  @$pb.TagNumber(12)
  void clearTp() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get ms => $_getSZ(12);
  @$pb.TagNumber(13)
  set ms($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasMs() => $_has(12);
  @$pb.TagNumber(13)
  void clearMs() => $_clearField(13);
}

class GetQualityRequest extends $pb.GeneratedMessage {
  factory GetQualityRequest() => GetQualityRequest._();

  GetQualityRequest._();

  factory GetQualityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQualityRequest()..mergeFromBuffer(data, registry);
  factory GetQualityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQualityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetQualityRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetQualityRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQualityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQualityRequest copyWith(void Function(GetQualityRequest) updates) =>
      super.copyWith((message) => updates(message as GetQualityRequest))
          as GetQualityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetQualityRequest() / GetQualityRequest.new instead')
  static GetQualityRequest create() => GetQualityRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetQualityRequest._();
  @$core.override
  GetQualityRequest createEmptyInstance() => GetQualityRequest._();
  @$core.pragma('dart2js:noInline')
  static GetQualityRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetQualityRequest>(
          GetQualityRequest.$_createMessage);
  static GetQualityRequest? _defaultInstance;
}

class GetQualityResponse extends $pb.GeneratedMessage {
  factory GetQualityResponse() => GetQualityResponse._();

  GetQualityResponse._();

  factory GetQualityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQualityResponse()..mergeFromBuffer(data, registry);
  factory GetQualityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQualityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetQualityResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: GetQualityResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQualityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQualityResponse copyWith(void Function(GetQualityResponse) updates) =>
      super.copyWith((message) => updates(message as GetQualityResponse))
          as GetQualityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetQualityResponse() / GetQualityResponse.new instead')
  static GetQualityResponse create() => GetQualityResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetQualityResponse._();
  @$core.override
  GetQualityResponse createEmptyInstance() => GetQualityResponse._();
  @$core.pragma('dart2js:noInline')
  static GetQualityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetQualityResponse>(
          GetQualityResponse.$_createMessage);
  static GetQualityResponse? _defaultInstance;
}

class SetAlternativeFrequencyRequest extends $pb.GeneratedMessage {
  factory SetAlternativeFrequencyRequest({
    $core.int? frequency,
  }) {
    final result = SetAlternativeFrequencyRequest._();
    if (frequency != null) result.frequency = frequency;
    return result;
  }

  SetAlternativeFrequencyRequest._();

  factory SetAlternativeFrequencyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAlternativeFrequencyRequest()..mergeFromBuffer(data, registry);
  factory SetAlternativeFrequencyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAlternativeFrequencyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAlternativeFrequencyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetAlternativeFrequencyRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'frequency', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAlternativeFrequencyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAlternativeFrequencyRequest copyWith(
          void Function(SetAlternativeFrequencyRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SetAlternativeFrequencyRequest))
          as SetAlternativeFrequencyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetAlternativeFrequencyRequest() / SetAlternativeFrequencyRequest.new instead')
  static SetAlternativeFrequencyRequest create() =>
      SetAlternativeFrequencyRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetAlternativeFrequencyRequest._();
  @$core.override
  SetAlternativeFrequencyRequest createEmptyInstance() =>
      SetAlternativeFrequencyRequest._();
  @$core.pragma('dart2js:noInline')
  static SetAlternativeFrequencyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetAlternativeFrequencyRequest>(
          SetAlternativeFrequencyRequest.$_createMessage);
  static SetAlternativeFrequencyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get frequency => $_getIZ(0);
  @$pb.TagNumber(1)
  set frequency($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrequency() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrequency() => $_clearField(1);
}

class SetAlternativeFrequencyResponse extends $pb.GeneratedMessage {
  factory SetAlternativeFrequencyResponse({
    $core.int? frequency,
  }) {
    final result = SetAlternativeFrequencyResponse._();
    if (frequency != null) result.frequency = frequency;
    return result;
  }

  SetAlternativeFrequencyResponse._();

  factory SetAlternativeFrequencyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAlternativeFrequencyResponse()..mergeFromBuffer(data, registry);
  factory SetAlternativeFrequencyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAlternativeFrequencyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAlternativeFrequencyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: SetAlternativeFrequencyResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'frequency', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAlternativeFrequencyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAlternativeFrequencyResponse copyWith(
          void Function(SetAlternativeFrequencyResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SetAlternativeFrequencyResponse))
          as SetAlternativeFrequencyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetAlternativeFrequencyResponse() / SetAlternativeFrequencyResponse.new instead')
  static SetAlternativeFrequencyResponse create() =>
      SetAlternativeFrequencyResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetAlternativeFrequencyResponse._();
  @$core.override
  SetAlternativeFrequencyResponse createEmptyInstance() =>
      SetAlternativeFrequencyResponse._();
  @$core.pragma('dart2js:noInline')
  static SetAlternativeFrequencyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetAlternativeFrequencyResponse>(
          SetAlternativeFrequencyResponse.$_createMessage);
  static SetAlternativeFrequencyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get frequency => $_getIZ(0);
  @$pb.TagNumber(1)
  set frequency($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrequency() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrequency() => $_clearField(1);
}

class StatusRequest extends $pb.GeneratedMessage {
  factory StatusRequest() => StatusRequest._();

  StatusRequest._();

  factory StatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusRequest()..mergeFromBuffer(data, registry);
  factory StatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StatusRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: StatusRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusRequest copyWith(void Function(StatusRequest) updates) =>
      super.copyWith((message) => updates(message as StatusRequest))
          as StatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StatusRequest() / StatusRequest.new instead')
  static StatusRequest create() => StatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => StatusRequest._();
  @$core.override
  StatusRequest createEmptyInstance() => StatusRequest._();
  @$core.pragma('dart2js:noInline')
  static StatusRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StatusRequest>(
          StatusRequest.$_createMessage);
  static StatusRequest? _defaultInstance;
}

class BandStatus extends $pb.GeneratedMessage {
  factory BandStatus({
    Band? band,
  }) {
    final result = BandStatus._();
    if (band != null) result.band = band;
    return result;
  }

  BandStatus._();

  factory BandStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BandStatus()..mergeFromBuffer(data, registry);
  factory BandStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BandStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BandStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: BandStatus.$_createMessage)
    ..aE<Band>(1, _omitFieldNames ? '' : 'band', enumValues: Band.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BandStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BandStatus copyWith(void Function(BandStatus) updates) =>
      super.copyWith((message) => updates(message as BandStatus)) as BandStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BandStatus() / BandStatus.new instead')
  static BandStatus create() => BandStatus._();
  static $pb.GeneratedMessage $_createMessage() => BandStatus._();
  @$core.override
  BandStatus createEmptyInstance() => BandStatus._();
  @$core.pragma('dart2js:noInline')
  static BandStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BandStatus>(BandStatus.$_createMessage);
  static BandStatus? _defaultInstance;

  @$pb.TagNumber(1)
  Band get band => $_getN(0);
  @$pb.TagNumber(1)
  set band(Band value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBand() => $_has(0);
  @$pb.TagNumber(1)
  void clearBand() => $_clearField(1);
}

class FrequencyStatus extends $pb.GeneratedMessage {
  factory FrequencyStatus({
    $core.int? frequency,
  }) {
    final result = FrequencyStatus._();
    if (frequency != null) result.frequency = frequency;
    return result;
  }

  FrequencyStatus._();

  factory FrequencyStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FrequencyStatus()..mergeFromBuffer(data, registry);
  factory FrequencyStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FrequencyStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FrequencyStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: FrequencyStatus.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'frequency', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FrequencyStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FrequencyStatus copyWith(void Function(FrequencyStatus) updates) =>
      super.copyWith((message) => updates(message as FrequencyStatus))
          as FrequencyStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FrequencyStatus() / FrequencyStatus.new instead')
  static FrequencyStatus create() => FrequencyStatus._();
  static $pb.GeneratedMessage $_createMessage() => FrequencyStatus._();
  @$core.override
  FrequencyStatus createEmptyInstance() => FrequencyStatus._();
  @$core.pragma('dart2js:noInline')
  static FrequencyStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FrequencyStatus>(
          FrequencyStatus.$_createMessage);
  static FrequencyStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get frequency => $_getIZ(0);
  @$pb.TagNumber(1)
  set frequency($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrequency() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrequency() => $_clearField(1);
}

class PlayStatus extends $pb.GeneratedMessage {
  factory PlayStatus({
    $core.bool? playing,
  }) {
    final result = PlayStatus._();
    if (playing != null) result.playing = playing;
    return result;
  }

  PlayStatus._();

  factory PlayStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PlayStatus()..mergeFromBuffer(data, registry);
  factory PlayStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PlayStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlayStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: PlayStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'playing')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayStatus copyWith(void Function(PlayStatus) updates) =>
      super.copyWith((message) => updates(message as PlayStatus)) as PlayStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PlayStatus() / PlayStatus.new instead')
  static PlayStatus create() => PlayStatus._();
  static $pb.GeneratedMessage $_createMessage() => PlayStatus._();
  @$core.override
  PlayStatus createEmptyInstance() => PlayStatus._();
  @$core.pragma('dart2js:noInline')
  static PlayStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PlayStatus>(PlayStatus.$_createMessage);
  static PlayStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get playing => $_getBF(0);
  @$pb.TagNumber(1)
  set playing($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaying() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaying() => $_clearField(1);
}

class ScanStatus extends $pb.GeneratedMessage {
  factory ScanStatus({
    $core.bool? stationFound,
  }) {
    final result = ScanStatus._();
    if (stationFound != null) result.stationFound = stationFound;
    return result;
  }

  ScanStatus._();

  factory ScanStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStatus()..mergeFromBuffer(data, registry);
  factory ScanStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScanStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScanStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: ScanStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'stationFound')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScanStatus copyWith(void Function(ScanStatus) updates) =>
      super.copyWith((message) => updates(message as ScanStatus)) as ScanStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ScanStatus() / ScanStatus.new instead')
  static ScanStatus create() => ScanStatus._();
  static $pb.GeneratedMessage $_createMessage() => ScanStatus._();
  @$core.override
  ScanStatus createEmptyInstance() => ScanStatus._();
  @$core.pragma('dart2js:noInline')
  static ScanStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ScanStatus>(ScanStatus.$_createMessage);
  static ScanStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get stationFound => $_getBF(0);
  @$pb.TagNumber(1)
  set stationFound($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStationFound() => $_has(0);
  @$pb.TagNumber(1)
  void clearStationFound() => $_clearField(1);
}

class StereoStatus extends $pb.GeneratedMessage {
  factory StereoStatus({
    StereoMode? mode,
  }) {
    final result = StereoStatus._();
    if (mode != null) result.mode = mode;
    return result;
  }

  StereoStatus._();

  factory StereoStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StereoStatus()..mergeFromBuffer(data, registry);
  factory StereoStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StereoStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StereoStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: StereoStatus.$_createMessage)
    ..aE<StereoMode>(1, _omitFieldNames ? '' : 'mode',
        enumValues: StereoMode.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StereoStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StereoStatus copyWith(void Function(StereoStatus) updates) =>
      super.copyWith((message) => updates(message as StereoStatus))
          as StereoStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StereoStatus() / StereoStatus.new instead')
  static StereoStatus create() => StereoStatus._();
  static $pb.GeneratedMessage $_createMessage() => StereoStatus._();
  @$core.override
  StereoStatus createEmptyInstance() => StereoStatus._();
  @$core.pragma('dart2js:noInline')
  static StereoStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StereoStatus>(
          StereoStatus.$_createMessage);
  static StereoStatus? _defaultInstance;

  @$pb.TagNumber(1)
  StereoMode get mode => $_getN(0);
  @$pb.TagNumber(1)
  set mode(StereoMode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);
}

enum StatusResponse_Status { band, frequency, play, stereo, scan, notSet }

class StatusResponse extends $pb.GeneratedMessage {
  factory StatusResponse({
    BandStatus? band,
    FrequencyStatus? frequency,
    PlayStatus? play,
    StereoStatus? stereo,
    ScanStatus? scan,
  }) {
    final result = StatusResponse._();
    if (band != null) result.band = band;
    if (frequency != null) result.frequency = frequency;
    if (play != null) result.play = play;
    if (stereo != null) result.stereo = stereo;
    if (scan != null) result.scan = scan;
    return result;
  }

  StatusResponse._();

  factory StatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusResponse()..mergeFromBuffer(data, registry);
  factory StatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusResponse()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, StatusResponse_Status>
      _StatusResponse_StatusByTag = {
    1: StatusResponse_Status.band,
    2: StatusResponse_Status.frequency,
    3: StatusResponse_Status.play,
    4: StatusResponse_Status.stereo,
    5: StatusResponse_Status.scan,
    0: StatusResponse_Status.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StatusResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'automotivegradelinux'),
      createEmptyInstance: StatusResponse.$_createMessage)
    ..oo(0, [1, 2, 3, 4, 5])
    ..aOM<BandStatus>(1, _omitFieldNames ? '' : 'band',
        subBuilder: BandStatus.$_createMessage)
    ..aOM<FrequencyStatus>(2, _omitFieldNames ? '' : 'frequency',
        subBuilder: FrequencyStatus.$_createMessage)
    ..aOM<PlayStatus>(3, _omitFieldNames ? '' : 'play',
        subBuilder: PlayStatus.$_createMessage)
    ..aOM<StereoStatus>(4, _omitFieldNames ? '' : 'stereo',
        subBuilder: StereoStatus.$_createMessage)
    ..aOM<ScanStatus>(5, _omitFieldNames ? '' : 'scan',
        subBuilder: ScanStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusResponse copyWith(void Function(StatusResponse) updates) =>
      super.copyWith((message) => updates(message as StatusResponse))
          as StatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StatusResponse() / StatusResponse.new instead')
  static StatusResponse create() => StatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => StatusResponse._();
  @$core.override
  StatusResponse createEmptyInstance() => StatusResponse._();
  @$core.pragma('dart2js:noInline')
  static StatusResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StatusResponse>(
          StatusResponse.$_createMessage);
  static StatusResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  StatusResponse_Status whichStatus() =>
      _StatusResponse_StatusByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  BandStatus get band => $_getN(0);
  @$pb.TagNumber(1)
  set band(BandStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasBand() => $_has(0);
  @$pb.TagNumber(1)
  void clearBand() => $_clearField(1);
  @$pb.TagNumber(1)
  BandStatus ensureBand() => $_ensure(0);

  @$pb.TagNumber(2)
  FrequencyStatus get frequency => $_getN(1);
  @$pb.TagNumber(2)
  set frequency(FrequencyStatus value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasFrequency() => $_has(1);
  @$pb.TagNumber(2)
  void clearFrequency() => $_clearField(2);
  @$pb.TagNumber(2)
  FrequencyStatus ensureFrequency() => $_ensure(1);

  @$pb.TagNumber(3)
  PlayStatus get play => $_getN(2);
  @$pb.TagNumber(3)
  set play(PlayStatus value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPlay() => $_has(2);
  @$pb.TagNumber(3)
  void clearPlay() => $_clearField(3);
  @$pb.TagNumber(3)
  PlayStatus ensurePlay() => $_ensure(2);

  @$pb.TagNumber(4)
  StereoStatus get stereo => $_getN(3);
  @$pb.TagNumber(4)
  set stereo(StereoStatus value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasStereo() => $_has(3);
  @$pb.TagNumber(4)
  void clearStereo() => $_clearField(4);
  @$pb.TagNumber(4)
  StereoStatus ensureStereo() => $_ensure(3);

  @$pb.TagNumber(5)
  ScanStatus get scan => $_getN(4);
  @$pb.TagNumber(5)
  set scan(ScanStatus value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasScan() => $_has(4);
  @$pb.TagNumber(5)
  void clearScan() => $_clearField(5);
  @$pb.TagNumber(5)
  ScanStatus ensureScan() => $_ensure(4);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
