// This is a generated file - do not edit.
//
// Generated from agl_shell.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ActivateRequest extends $pb.GeneratedMessage {
  factory ActivateRequest({
    $core.String? appId,
    $core.String? outputName,
  }) {
    final result = ActivateRequest._();
    if (appId != null) result.appId = appId;
    if (outputName != null) result.outputName = outputName;
    return result;
  }

  ActivateRequest._();

  factory ActivateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActivateRequest()..mergeFromBuffer(data, registry);
  factory ActivateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActivateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActivateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: ActivateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..aOS(2, _omitFieldNames ? '' : 'outputName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivateRequest copyWith(void Function(ActivateRequest) updates) =>
      super.copyWith((message) => updates(message as ActivateRequest))
          as ActivateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActivateRequest() / ActivateRequest.new instead')
  static ActivateRequest create() => ActivateRequest._();
  static $pb.GeneratedMessage $_createMessage() => ActivateRequest._();
  @$core.override
  ActivateRequest createEmptyInstance() => ActivateRequest._();
  @$core.pragma('dart2js:noInline')
  static ActivateRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActivateRequest>(
          ActivateRequest.$_createMessage);
  static ActivateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get outputName => $_getSZ(1);
  @$pb.TagNumber(2)
  set outputName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOutputName() => $_has(1);
  @$pb.TagNumber(2)
  void clearOutputName() => $_clearField(2);
}

class ActivateResponse extends $pb.GeneratedMessage {
  factory ActivateResponse() => ActivateResponse._();

  ActivateResponse._();

  factory ActivateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActivateResponse()..mergeFromBuffer(data, registry);
  factory ActivateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActivateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActivateResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: ActivateResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivateResponse copyWith(void Function(ActivateResponse) updates) =>
      super.copyWith((message) => updates(message as ActivateResponse))
          as ActivateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActivateResponse() / ActivateResponse.new instead')
  static ActivateResponse create() => ActivateResponse._();
  static $pb.GeneratedMessage $_createMessage() => ActivateResponse._();
  @$core.override
  ActivateResponse createEmptyInstance() => ActivateResponse._();
  @$core.pragma('dart2js:noInline')
  static ActivateResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActivateResponse>(
          ActivateResponse.$_createMessage);
  static ActivateResponse? _defaultInstance;
}

class DeactivateRequest extends $pb.GeneratedMessage {
  factory DeactivateRequest({
    $core.String? appId,
  }) {
    final result = DeactivateRequest._();
    if (appId != null) result.appId = appId;
    return result;
  }

  DeactivateRequest._();

  factory DeactivateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeactivateRequest()..mergeFromBuffer(data, registry);
  factory DeactivateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeactivateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeactivateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: DeactivateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeactivateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeactivateRequest copyWith(void Function(DeactivateRequest) updates) =>
      super.copyWith((message) => updates(message as DeactivateRequest))
          as DeactivateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeactivateRequest() / DeactivateRequest.new instead')
  static DeactivateRequest create() => DeactivateRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeactivateRequest._();
  @$core.override
  DeactivateRequest createEmptyInstance() => DeactivateRequest._();
  @$core.pragma('dart2js:noInline')
  static DeactivateRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeactivateRequest>(
          DeactivateRequest.$_createMessage);
  static DeactivateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);
}

class DeactivateResponse extends $pb.GeneratedMessage {
  factory DeactivateResponse() => DeactivateResponse._();

  DeactivateResponse._();

  factory DeactivateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeactivateResponse()..mergeFromBuffer(data, registry);
  factory DeactivateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeactivateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeactivateResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: DeactivateResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeactivateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeactivateResponse copyWith(void Function(DeactivateResponse) updates) =>
      super.copyWith((message) => updates(message as DeactivateResponse))
          as DeactivateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeactivateResponse() / DeactivateResponse.new instead')
  static DeactivateResponse create() => DeactivateResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeactivateResponse._();
  @$core.override
  DeactivateResponse createEmptyInstance() => DeactivateResponse._();
  @$core.pragma('dart2js:noInline')
  static DeactivateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeactivateResponse>(
          DeactivateResponse.$_createMessage);
  static DeactivateResponse? _defaultInstance;
}

class SplitRequest extends $pb.GeneratedMessage {
  factory SplitRequest({
    $core.String? appId,
    $core.int? tileOrientation,
    $core.int? width,
    $core.int? sticky,
    $core.String? outputName,
  }) {
    final result = SplitRequest._();
    if (appId != null) result.appId = appId;
    if (tileOrientation != null) result.tileOrientation = tileOrientation;
    if (width != null) result.width = width;
    if (sticky != null) result.sticky = sticky;
    if (outputName != null) result.outputName = outputName;
    return result;
  }

  SplitRequest._();

  factory SplitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SplitRequest()..mergeFromBuffer(data, registry);
  factory SplitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SplitRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SplitRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: SplitRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..aI(2, _omitFieldNames ? '' : 'tileOrientation')
    ..aI(3, _omitFieldNames ? '' : 'width')
    ..aI(4, _omitFieldNames ? '' : 'sticky')
    ..aOS(5, _omitFieldNames ? '' : 'outputName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SplitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SplitRequest copyWith(void Function(SplitRequest) updates) =>
      super.copyWith((message) => updates(message as SplitRequest))
          as SplitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SplitRequest() / SplitRequest.new instead')
  static SplitRequest create() => SplitRequest._();
  static $pb.GeneratedMessage $_createMessage() => SplitRequest._();
  @$core.override
  SplitRequest createEmptyInstance() => SplitRequest._();
  @$core.pragma('dart2js:noInline')
  static SplitRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SplitRequest>(
          SplitRequest.$_createMessage);
  static SplitRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get tileOrientation => $_getIZ(1);
  @$pb.TagNumber(2)
  set tileOrientation($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTileOrientation() => $_has(1);
  @$pb.TagNumber(2)
  void clearTileOrientation() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get width => $_getIZ(2);
  @$pb.TagNumber(3)
  set width($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWidth() => $_has(2);
  @$pb.TagNumber(3)
  void clearWidth() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get sticky => $_getIZ(3);
  @$pb.TagNumber(4)
  set sticky($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSticky() => $_has(3);
  @$pb.TagNumber(4)
  void clearSticky() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get outputName => $_getSZ(4);
  @$pb.TagNumber(5)
  set outputName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOutputName() => $_has(4);
  @$pb.TagNumber(5)
  void clearOutputName() => $_clearField(5);
}

class SplitResponse extends $pb.GeneratedMessage {
  factory SplitResponse() => SplitResponse._();

  SplitResponse._();

  factory SplitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SplitResponse()..mergeFromBuffer(data, registry);
  factory SplitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SplitResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SplitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: SplitResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SplitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SplitResponse copyWith(void Function(SplitResponse) updates) =>
      super.copyWith((message) => updates(message as SplitResponse))
          as SplitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SplitResponse() / SplitResponse.new instead')
  static SplitResponse create() => SplitResponse._();
  static $pb.GeneratedMessage $_createMessage() => SplitResponse._();
  @$core.override
  SplitResponse createEmptyInstance() => SplitResponse._();
  @$core.pragma('dart2js:noInline')
  static SplitResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SplitResponse>(
          SplitResponse.$_createMessage);
  static SplitResponse? _defaultInstance;
}

class FloatRequest extends $pb.GeneratedMessage {
  factory FloatRequest({
    $core.String? appId,
    $core.int? xPos,
    $core.int? yPos,
  }) {
    final result = FloatRequest._();
    if (appId != null) result.appId = appId;
    if (xPos != null) result.xPos = xPos;
    if (yPos != null) result.yPos = yPos;
    return result;
  }

  FloatRequest._();

  factory FloatRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FloatRequest()..mergeFromBuffer(data, registry);
  factory FloatRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FloatRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FloatRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: FloatRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..aI(2, _omitFieldNames ? '' : 'xPos')
    ..aI(3, _omitFieldNames ? '' : 'yPos')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FloatRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FloatRequest copyWith(void Function(FloatRequest) updates) =>
      super.copyWith((message) => updates(message as FloatRequest))
          as FloatRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FloatRequest() / FloatRequest.new instead')
  static FloatRequest create() => FloatRequest._();
  static $pb.GeneratedMessage $_createMessage() => FloatRequest._();
  @$core.override
  FloatRequest createEmptyInstance() => FloatRequest._();
  @$core.pragma('dart2js:noInline')
  static FloatRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FloatRequest>(
          FloatRequest.$_createMessage);
  static FloatRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get xPos => $_getIZ(1);
  @$pb.TagNumber(2)
  set xPos($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasXPos() => $_has(1);
  @$pb.TagNumber(2)
  void clearXPos() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get yPos => $_getIZ(2);
  @$pb.TagNumber(3)
  set yPos($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasYPos() => $_has(2);
  @$pb.TagNumber(3)
  void clearYPos() => $_clearField(3);
}

class FloatResponse extends $pb.GeneratedMessage {
  factory FloatResponse() => FloatResponse._();

  FloatResponse._();

  factory FloatResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FloatResponse()..mergeFromBuffer(data, registry);
  factory FloatResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FloatResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FloatResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: FloatResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FloatResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FloatResponse copyWith(void Function(FloatResponse) updates) =>
      super.copyWith((message) => updates(message as FloatResponse))
          as FloatResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FloatResponse() / FloatResponse.new instead')
  static FloatResponse create() => FloatResponse._();
  static $pb.GeneratedMessage $_createMessage() => FloatResponse._();
  @$core.override
  FloatResponse createEmptyInstance() => FloatResponse._();
  @$core.pragma('dart2js:noInline')
  static FloatResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FloatResponse>(
          FloatResponse.$_createMessage);
  static FloatResponse? _defaultInstance;
}

class AppStateRequest extends $pb.GeneratedMessage {
  factory AppStateRequest() => AppStateRequest._();

  AppStateRequest._();

  factory AppStateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppStateRequest()..mergeFromBuffer(data, registry);
  factory AppStateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppStateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppStateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppStateRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppStateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppStateRequest copyWith(void Function(AppStateRequest) updates) =>
      super.copyWith((message) => updates(message as AppStateRequest))
          as AppStateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppStateRequest() / AppStateRequest.new instead')
  static AppStateRequest create() => AppStateRequest._();
  static $pb.GeneratedMessage $_createMessage() => AppStateRequest._();
  @$core.override
  AppStateRequest createEmptyInstance() => AppStateRequest._();
  @$core.pragma('dart2js:noInline')
  static AppStateRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppStateRequest>(
          AppStateRequest.$_createMessage);
  static AppStateRequest? _defaultInstance;
}

class AppStateResponse extends $pb.GeneratedMessage {
  factory AppStateResponse({
    $core.int? state,
    $core.String? appId,
  }) {
    final result = AppStateResponse._();
    if (state != null) result.state = state;
    if (appId != null) result.appId = appId;
    return result;
  }

  AppStateResponse._();

  factory AppStateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppStateResponse()..mergeFromBuffer(data, registry);
  factory AppStateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppStateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppStateResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppStateResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'state')
    ..aOS(2, _omitFieldNames ? '' : 'appId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppStateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppStateResponse copyWith(void Function(AppStateResponse) updates) =>
      super.copyWith((message) => updates(message as AppStateResponse))
          as AppStateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppStateResponse() / AppStateResponse.new instead')
  static AppStateResponse create() => AppStateResponse._();
  static $pb.GeneratedMessage $_createMessage() => AppStateResponse._();
  @$core.override
  AppStateResponse createEmptyInstance() => AppStateResponse._();
  @$core.pragma('dart2js:noInline')
  static AppStateResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppStateResponse>(
          AppStateResponse.$_createMessage);
  static AppStateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get state => $_getIZ(0);
  @$pb.TagNumber(1)
  set state($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get appId => $_getSZ(1);
  @$pb.TagNumber(2)
  set appId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAppId() => $_has(1);
  @$pb.TagNumber(2)
  void clearAppId() => $_clearField(2);
}

class OutputRequest extends $pb.GeneratedMessage {
  factory OutputRequest() => OutputRequest._();

  OutputRequest._();

  factory OutputRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OutputRequest()..mergeFromBuffer(data, registry);
  factory OutputRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OutputRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OutputRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: OutputRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OutputRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OutputRequest copyWith(void Function(OutputRequest) updates) =>
      super.copyWith((message) => updates(message as OutputRequest))
          as OutputRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OutputRequest() / OutputRequest.new instead')
  static OutputRequest create() => OutputRequest._();
  static $pb.GeneratedMessage $_createMessage() => OutputRequest._();
  @$core.override
  OutputRequest createEmptyInstance() => OutputRequest._();
  @$core.pragma('dart2js:noInline')
  static OutputRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OutputRequest>(
          OutputRequest.$_createMessage);
  static OutputRequest? _defaultInstance;
}

class OutputResponse extends $pb.GeneratedMessage {
  factory OutputResponse({
    $core.String? name,
  }) {
    final result = OutputResponse._();
    if (name != null) result.name = name;
    return result;
  }

  OutputResponse._();

  factory OutputResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OutputResponse()..mergeFromBuffer(data, registry);
  factory OutputResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OutputResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OutputResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: OutputResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OutputResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OutputResponse copyWith(void Function(OutputResponse) updates) =>
      super.copyWith((message) => updates(message as OutputResponse))
          as OutputResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OutputResponse() / OutputResponse.new instead')
  static OutputResponse create() => OutputResponse._();
  static $pb.GeneratedMessage $_createMessage() => OutputResponse._();
  @$core.override
  OutputResponse createEmptyInstance() => OutputResponse._();
  @$core.pragma('dart2js:noInline')
  static OutputResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OutputResponse>(
          OutputResponse.$_createMessage);
  static OutputResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class ListOutputResponse extends $pb.GeneratedMessage {
  factory ListOutputResponse({
    $core.Iterable<OutputResponse>? outputs,
  }) {
    final result = ListOutputResponse._();
    if (outputs != null) result.outputs.addAll(outputs);
    return result;
  }

  ListOutputResponse._();

  factory ListOutputResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListOutputResponse()..mergeFromBuffer(data, registry);
  factory ListOutputResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListOutputResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListOutputResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: ListOutputResponse.$_createMessage)
    ..pPM<OutputResponse>(1, _omitFieldNames ? '' : 'outputs',
        subBuilder: OutputResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListOutputResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListOutputResponse copyWith(void Function(ListOutputResponse) updates) =>
      super.copyWith((message) => updates(message as ListOutputResponse))
          as ListOutputResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListOutputResponse() / ListOutputResponse.new instead')
  static ListOutputResponse create() => ListOutputResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListOutputResponse._();
  @$core.override
  ListOutputResponse createEmptyInstance() => ListOutputResponse._();
  @$core.pragma('dart2js:noInline')
  static ListOutputResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListOutputResponse>(
          ListOutputResponse.$_createMessage);
  static ListOutputResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OutputResponse> get outputs => $_getList(0);
}

class NormalRequest extends $pb.GeneratedMessage {
  factory NormalRequest({
    $core.String? appId,
  }) {
    final result = NormalRequest._();
    if (appId != null) result.appId = appId;
    return result;
  }

  NormalRequest._();

  factory NormalRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NormalRequest()..mergeFromBuffer(data, registry);
  factory NormalRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NormalRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NormalRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: NormalRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NormalRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NormalRequest copyWith(void Function(NormalRequest) updates) =>
      super.copyWith((message) => updates(message as NormalRequest))
          as NormalRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NormalRequest() / NormalRequest.new instead')
  static NormalRequest create() => NormalRequest._();
  static $pb.GeneratedMessage $_createMessage() => NormalRequest._();
  @$core.override
  NormalRequest createEmptyInstance() => NormalRequest._();
  @$core.pragma('dart2js:noInline')
  static NormalRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NormalRequest>(
          NormalRequest.$_createMessage);
  static NormalRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);
}

class NormalResponse extends $pb.GeneratedMessage {
  factory NormalResponse() => NormalResponse._();

  NormalResponse._();

  factory NormalResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NormalResponse()..mergeFromBuffer(data, registry);
  factory NormalResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NormalResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NormalResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: NormalResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NormalResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NormalResponse copyWith(void Function(NormalResponse) updates) =>
      super.copyWith((message) => updates(message as NormalResponse))
          as NormalResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NormalResponse() / NormalResponse.new instead')
  static NormalResponse create() => NormalResponse._();
  static $pb.GeneratedMessage $_createMessage() => NormalResponse._();
  @$core.override
  NormalResponse createEmptyInstance() => NormalResponse._();
  @$core.pragma('dart2js:noInline')
  static NormalResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NormalResponse>(
          NormalResponse.$_createMessage);
  static NormalResponse? _defaultInstance;
}

class FullscreenRequest extends $pb.GeneratedMessage {
  factory FullscreenRequest({
    $core.String? appId,
  }) {
    final result = FullscreenRequest._();
    if (appId != null) result.appId = appId;
    return result;
  }

  FullscreenRequest._();

  factory FullscreenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FullscreenRequest()..mergeFromBuffer(data, registry);
  factory FullscreenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FullscreenRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FullscreenRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: FullscreenRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FullscreenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FullscreenRequest copyWith(void Function(FullscreenRequest) updates) =>
      super.copyWith((message) => updates(message as FullscreenRequest))
          as FullscreenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FullscreenRequest() / FullscreenRequest.new instead')
  static FullscreenRequest create() => FullscreenRequest._();
  static $pb.GeneratedMessage $_createMessage() => FullscreenRequest._();
  @$core.override
  FullscreenRequest createEmptyInstance() => FullscreenRequest._();
  @$core.pragma('dart2js:noInline')
  static FullscreenRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FullscreenRequest>(
          FullscreenRequest.$_createMessage);
  static FullscreenRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);
}

class FullscreenResponse extends $pb.GeneratedMessage {
  factory FullscreenResponse() => FullscreenResponse._();

  FullscreenResponse._();

  factory FullscreenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FullscreenResponse()..mergeFromBuffer(data, registry);
  factory FullscreenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FullscreenResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FullscreenResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: FullscreenResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FullscreenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FullscreenResponse copyWith(void Function(FullscreenResponse) updates) =>
      super.copyWith((message) => updates(message as FullscreenResponse))
          as FullscreenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FullscreenResponse() / FullscreenResponse.new instead')
  static FullscreenResponse create() => FullscreenResponse._();
  static $pb.GeneratedMessage $_createMessage() => FullscreenResponse._();
  @$core.override
  FullscreenResponse createEmptyInstance() => FullscreenResponse._();
  @$core.pragma('dart2js:noInline')
  static FullscreenResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FullscreenResponse>(
          FullscreenResponse.$_createMessage);
  static FullscreenResponse? _defaultInstance;
}

class AppOnOutputRequest extends $pb.GeneratedMessage {
  factory AppOnOutputRequest({
    $core.String? appId,
    $core.String? output,
  }) {
    final result = AppOnOutputRequest._();
    if (appId != null) result.appId = appId;
    if (output != null) result.output = output;
    return result;
  }

  AppOnOutputRequest._();

  factory AppOnOutputRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOnOutputRequest()..mergeFromBuffer(data, registry);
  factory AppOnOutputRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOnOutputRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppOnOutputRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppOnOutputRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..aOS(2, _omitFieldNames ? '' : 'output')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOnOutputRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOnOutputRequest copyWith(void Function(AppOnOutputRequest) updates) =>
      super.copyWith((message) => updates(message as AppOnOutputRequest))
          as AppOnOutputRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppOnOutputRequest() / AppOnOutputRequest.new instead')
  static AppOnOutputRequest create() => AppOnOutputRequest._();
  static $pb.GeneratedMessage $_createMessage() => AppOnOutputRequest._();
  @$core.override
  AppOnOutputRequest createEmptyInstance() => AppOnOutputRequest._();
  @$core.pragma('dart2js:noInline')
  static AppOnOutputRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppOnOutputRequest>(
          AppOnOutputRequest.$_createMessage);
  static AppOnOutputRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get output => $_getSZ(1);
  @$pb.TagNumber(2)
  set output($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOutput() => $_has(1);
  @$pb.TagNumber(2)
  void clearOutput() => $_clearField(2);
}

class AppOnOutputResponse extends $pb.GeneratedMessage {
  factory AppOnOutputResponse() => AppOnOutputResponse._();

  AppOnOutputResponse._();

  factory AppOnOutputResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOnOutputResponse()..mergeFromBuffer(data, registry);
  factory AppOnOutputResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOnOutputResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppOnOutputResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppOnOutputResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOnOutputResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOnOutputResponse copyWith(void Function(AppOnOutputResponse) updates) =>
      super.copyWith((message) => updates(message as AppOnOutputResponse))
          as AppOnOutputResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use AppOnOutputResponse() / AppOnOutputResponse.new instead')
  static AppOnOutputResponse create() => AppOnOutputResponse._();
  static $pb.GeneratedMessage $_createMessage() => AppOnOutputResponse._();
  @$core.override
  AppOnOutputResponse createEmptyInstance() => AppOnOutputResponse._();
  @$core.pragma('dart2js:noInline')
  static AppOnOutputResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppOnOutputResponse>(
          AppOnOutputResponse.$_createMessage);
  static AppOnOutputResponse? _defaultInstance;
}

class AppPositionRequest extends $pb.GeneratedMessage {
  factory AppPositionRequest({
    $core.String? appId,
    $core.int? x,
    $core.int? y,
  }) {
    final result = AppPositionRequest._();
    if (appId != null) result.appId = appId;
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    return result;
  }

  AppPositionRequest._();

  factory AppPositionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppPositionRequest()..mergeFromBuffer(data, registry);
  factory AppPositionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppPositionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppPositionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppPositionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..aI(2, _omitFieldNames ? '' : 'x')
    ..aI(3, _omitFieldNames ? '' : 'y')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppPositionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppPositionRequest copyWith(void Function(AppPositionRequest) updates) =>
      super.copyWith((message) => updates(message as AppPositionRequest))
          as AppPositionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppPositionRequest() / AppPositionRequest.new instead')
  static AppPositionRequest create() => AppPositionRequest._();
  static $pb.GeneratedMessage $_createMessage() => AppPositionRequest._();
  @$core.override
  AppPositionRequest createEmptyInstance() => AppPositionRequest._();
  @$core.pragma('dart2js:noInline')
  static AppPositionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppPositionRequest>(
          AppPositionRequest.$_createMessage);
  static AppPositionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get x => $_getIZ(1);
  @$pb.TagNumber(2)
  set x($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasX() => $_has(1);
  @$pb.TagNumber(2)
  void clearX() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get y => $_getIZ(2);
  @$pb.TagNumber(3)
  set y($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasY() => $_has(2);
  @$pb.TagNumber(3)
  void clearY() => $_clearField(3);
}

class AppPositionResponse extends $pb.GeneratedMessage {
  factory AppPositionResponse() => AppPositionResponse._();

  AppPositionResponse._();

  factory AppPositionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppPositionResponse()..mergeFromBuffer(data, registry);
  factory AppPositionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppPositionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppPositionResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppPositionResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppPositionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppPositionResponse copyWith(void Function(AppPositionResponse) updates) =>
      super.copyWith((message) => updates(message as AppPositionResponse))
          as AppPositionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use AppPositionResponse() / AppPositionResponse.new instead')
  static AppPositionResponse create() => AppPositionResponse._();
  static $pb.GeneratedMessage $_createMessage() => AppPositionResponse._();
  @$core.override
  AppPositionResponse createEmptyInstance() => AppPositionResponse._();
  @$core.pragma('dart2js:noInline')
  static AppPositionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppPositionResponse>(
          AppPositionResponse.$_createMessage);
  static AppPositionResponse? _defaultInstance;
}

class AppScaleRequest extends $pb.GeneratedMessage {
  factory AppScaleRequest({
    $core.String? appId,
    $core.int? width,
    $core.int? height,
  }) {
    final result = AppScaleRequest._();
    if (appId != null) result.appId = appId;
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    return result;
  }

  AppScaleRequest._();

  factory AppScaleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppScaleRequest()..mergeFromBuffer(data, registry);
  factory AppScaleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppScaleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppScaleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppScaleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..aI(2, _omitFieldNames ? '' : 'width')
    ..aI(3, _omitFieldNames ? '' : 'height')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppScaleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppScaleRequest copyWith(void Function(AppScaleRequest) updates) =>
      super.copyWith((message) => updates(message as AppScaleRequest))
          as AppScaleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppScaleRequest() / AppScaleRequest.new instead')
  static AppScaleRequest create() => AppScaleRequest._();
  static $pb.GeneratedMessage $_createMessage() => AppScaleRequest._();
  @$core.override
  AppScaleRequest createEmptyInstance() => AppScaleRequest._();
  @$core.pragma('dart2js:noInline')
  static AppScaleRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppScaleRequest>(
          AppScaleRequest.$_createMessage);
  static AppScaleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get width => $_getIZ(1);
  @$pb.TagNumber(2)
  set width($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWidth() => $_has(1);
  @$pb.TagNumber(2)
  void clearWidth() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get height => $_getIZ(2);
  @$pb.TagNumber(3)
  set height($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHeight() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeight() => $_clearField(3);
}

class AppScaleResponse extends $pb.GeneratedMessage {
  factory AppScaleResponse() => AppScaleResponse._();

  AppScaleResponse._();

  factory AppScaleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppScaleResponse()..mergeFromBuffer(data, registry);
  factory AppScaleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppScaleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppScaleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppScaleResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppScaleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppScaleResponse copyWith(void Function(AppScaleResponse) updates) =>
      super.copyWith((message) => updates(message as AppScaleResponse))
          as AppScaleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppScaleResponse() / AppScaleResponse.new instead')
  static AppScaleResponse create() => AppScaleResponse._();
  static $pb.GeneratedMessage $_createMessage() => AppScaleResponse._();
  @$core.override
  AppScaleResponse createEmptyInstance() => AppScaleResponse._();
  @$core.pragma('dart2js:noInline')
  static AppScaleResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppScaleResponse>(
          AppScaleResponse.$_createMessage);
  static AppScaleResponse? _defaultInstance;
}

/// GetAppOutputsRequest is matched with a AppOutputsResponse event
class GetAppOutputsRequest extends $pb.GeneratedMessage {
  factory GetAppOutputsRequest({
    $core.String? appId,
  }) {
    final result = GetAppOutputsRequest._();
    if (appId != null) result.appId = appId;
    return result;
  }

  GetAppOutputsRequest._();

  factory GetAppOutputsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAppOutputsRequest()..mergeFromBuffer(data, registry);
  factory GetAppOutputsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAppOutputsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetAppOutputsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: GetAppOutputsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAppOutputsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAppOutputsRequest copyWith(void Function(GetAppOutputsRequest) updates) =>
      super.copyWith((message) => updates(message as GetAppOutputsRequest))
          as GetAppOutputsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetAppOutputsRequest() / GetAppOutputsRequest.new instead')
  static GetAppOutputsRequest create() => GetAppOutputsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetAppOutputsRequest._();
  @$core.override
  GetAppOutputsRequest createEmptyInstance() => GetAppOutputsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetAppOutputsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetAppOutputsRequest>(
          GetAppOutputsRequest.$_createMessage);
  static GetAppOutputsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);
}

class GetAppOutputsResponse extends $pb.GeneratedMessage {
  factory GetAppOutputsResponse() => GetAppOutputsResponse._();

  GetAppOutputsResponse._();

  factory GetAppOutputsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAppOutputsResponse()..mergeFromBuffer(data, registry);
  factory GetAppOutputsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAppOutputsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetAppOutputsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: GetAppOutputsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAppOutputsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAppOutputsResponse copyWith(
          void Function(GetAppOutputsResponse) updates) =>
      super.copyWith((message) => updates(message as GetAppOutputsResponse))
          as GetAppOutputsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetAppOutputsResponse() / GetAppOutputsResponse.new instead')
  static GetAppOutputsResponse create() => GetAppOutputsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetAppOutputsResponse._();
  @$core.override
  GetAppOutputsResponse createEmptyInstance() => GetAppOutputsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetAppOutputsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetAppOutputsResponse>(
          GetAppOutputsResponse.$_createMessage);
  static GetAppOutputsResponse? _defaultInstance;
}

/// for the events which clients must listen
class AppOutputsRequest extends $pb.GeneratedMessage {
  factory AppOutputsRequest() => AppOutputsRequest._();

  AppOutputsRequest._();

  factory AppOutputsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOutputsRequest()..mergeFromBuffer(data, registry);
  factory AppOutputsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOutputsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppOutputsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppOutputsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOutputsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOutputsRequest copyWith(void Function(AppOutputsRequest) updates) =>
      super.copyWith((message) => updates(message as AppOutputsRequest))
          as AppOutputsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppOutputsRequest() / AppOutputsRequest.new instead')
  static AppOutputsRequest create() => AppOutputsRequest._();
  static $pb.GeneratedMessage $_createMessage() => AppOutputsRequest._();
  @$core.override
  AppOutputsRequest createEmptyInstance() => AppOutputsRequest._();
  @$core.pragma('dart2js:noInline')
  static AppOutputsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppOutputsRequest>(
          AppOutputsRequest.$_createMessage);
  static AppOutputsRequest? _defaultInstance;
}

class AppOutputsResponse extends $pb.GeneratedMessage {
  factory AppOutputsResponse({
    $core.String? appId,
    $core.String? outputName,
  }) {
    final result = AppOutputsResponse._();
    if (appId != null) result.appId = appId;
    if (outputName != null) result.outputName = outputName;
    return result;
  }

  AppOutputsResponse._();

  factory AppOutputsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOutputsResponse()..mergeFromBuffer(data, registry);
  factory AppOutputsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOutputsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppOutputsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'agl_shell_ipc'),
      createEmptyInstance: AppOutputsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appId')
    ..aOS(2, _omitFieldNames ? '' : 'outputName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOutputsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOutputsResponse copyWith(void Function(AppOutputsResponse) updates) =>
      super.copyWith((message) => updates(message as AppOutputsResponse))
          as AppOutputsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppOutputsResponse() / AppOutputsResponse.new instead')
  static AppOutputsResponse create() => AppOutputsResponse._();
  static $pb.GeneratedMessage $_createMessage() => AppOutputsResponse._();
  @$core.override
  AppOutputsResponse createEmptyInstance() => AppOutputsResponse._();
  @$core.pragma('dart2js:noInline')
  static AppOutputsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppOutputsResponse>(
          AppOutputsResponse.$_createMessage);
  static AppOutputsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get outputName => $_getSZ(1);
  @$pb.TagNumber(2)
  set outputName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOutputName() => $_has(1);
  @$pb.TagNumber(2)
  void clearOutputName() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
