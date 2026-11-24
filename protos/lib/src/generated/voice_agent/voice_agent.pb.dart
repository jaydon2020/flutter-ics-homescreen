// This is a generated file - do not edit.
//
// Generated from voice_agent/voice_agent.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'voice_agent.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'voice_agent.pbenum.dart';

class Empty extends $pb.GeneratedMessage {
  factory Empty() => Empty._();

  Empty._();

  factory Empty.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Empty()..mergeFromBuffer(data, registry);
  factory Empty.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Empty()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Empty',
      createEmptyInstance: Empty.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Empty clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Empty copyWith(void Function(Empty) updates) =>
      super.copyWith((message) => updates(message as Empty)) as Empty;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Empty() / Empty.new instead')
  static Empty create() => Empty._();
  static $pb.GeneratedMessage $_createMessage() => Empty._();
  @$core.override
  Empty createEmptyInstance() => Empty._();
  @$core.pragma('dart2js:noInline')
  static Empty getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Empty>(Empty.$_createMessage);
  static Empty? _defaultInstance;
}

class ServiceStatus extends $pb.GeneratedMessage {
  factory ServiceStatus({
    $core.String? version,
    $core.bool? status,
    $core.String? wakeWord,
    $core.bool? onlineMode,
  }) {
    final result = ServiceStatus._();
    if (version != null) result.version = version;
    if (status != null) result.status = status;
    if (wakeWord != null) result.wakeWord = wakeWord;
    if (onlineMode != null) result.onlineMode = onlineMode;
    return result;
  }

  ServiceStatus._();

  factory ServiceStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServiceStatus()..mergeFromBuffer(data, registry);
  factory ServiceStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServiceStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServiceStatus',
      createEmptyInstance: ServiceStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..aOB(2, _omitFieldNames ? '' : 'status')
    ..aOS(3, _omitFieldNames ? '' : 'wakeWord')
    ..aOB(4, _omitFieldNames ? '' : 'onlineMode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServiceStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServiceStatus copyWith(void Function(ServiceStatus) updates) =>
      super.copyWith((message) => updates(message as ServiceStatus))
          as ServiceStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServiceStatus() / ServiceStatus.new instead')
  static ServiceStatus create() => ServiceStatus._();
  static $pb.GeneratedMessage $_createMessage() => ServiceStatus._();
  @$core.override
  ServiceStatus createEmptyInstance() => ServiceStatus._();
  @$core.pragma('dart2js:noInline')
  static ServiceStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ServiceStatus>(
          ServiceStatus.$_createMessage);
  static ServiceStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get status => $_getBF(1);
  @$pb.TagNumber(2)
  set status($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get wakeWord => $_getSZ(2);
  @$pb.TagNumber(3)
  set wakeWord($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWakeWord() => $_has(2);
  @$pb.TagNumber(3)
  void clearWakeWord() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get onlineMode => $_getBF(3);
  @$pb.TagNumber(4)
  set onlineMode($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOnlineMode() => $_has(3);
  @$pb.TagNumber(4)
  void clearOnlineMode() => $_clearField(4);
}

class VoiceAudio extends $pb.GeneratedMessage {
  factory VoiceAudio({
    $core.List<$core.int>? audioChunk,
    $core.String? audioFormat,
    $core.int? sampleRate,
    $core.String? language,
  }) {
    final result = VoiceAudio._();
    if (audioChunk != null) result.audioChunk = audioChunk;
    if (audioFormat != null) result.audioFormat = audioFormat;
    if (sampleRate != null) result.sampleRate = sampleRate;
    if (language != null) result.language = language;
    return result;
  }

  VoiceAudio._();

  factory VoiceAudio.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoiceAudio()..mergeFromBuffer(data, registry);
  factory VoiceAudio.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoiceAudio()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VoiceAudio',
      createEmptyInstance: VoiceAudio.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'audioChunk', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'audioFormat')
    ..aI(3, _omitFieldNames ? '' : 'sampleRate')
    ..aOS(4, _omitFieldNames ? '' : 'language')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoiceAudio clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoiceAudio copyWith(void Function(VoiceAudio) updates) =>
      super.copyWith((message) => updates(message as VoiceAudio)) as VoiceAudio;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VoiceAudio() / VoiceAudio.new instead')
  static VoiceAudio create() => VoiceAudio._();
  static $pb.GeneratedMessage $_createMessage() => VoiceAudio._();
  @$core.override
  VoiceAudio createEmptyInstance() => VoiceAudio._();
  @$core.pragma('dart2js:noInline')
  static VoiceAudio getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VoiceAudio>(VoiceAudio.$_createMessage);
  static VoiceAudio? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get audioChunk => $_getN(0);
  @$pb.TagNumber(1)
  set audioChunk($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAudioChunk() => $_has(0);
  @$pb.TagNumber(1)
  void clearAudioChunk() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get audioFormat => $_getSZ(1);
  @$pb.TagNumber(2)
  set audioFormat($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAudioFormat() => $_has(1);
  @$pb.TagNumber(2)
  void clearAudioFormat() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get sampleRate => $_getIZ(2);
  @$pb.TagNumber(3)
  set sampleRate($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSampleRate() => $_has(2);
  @$pb.TagNumber(3)
  void clearSampleRate() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get language => $_getSZ(3);
  @$pb.TagNumber(4)
  set language($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLanguage() => $_has(3);
  @$pb.TagNumber(4)
  void clearLanguage() => $_clearField(4);
}

class WakeWordStatus extends $pb.GeneratedMessage {
  factory WakeWordStatus({
    $core.bool? status,
  }) {
    final result = WakeWordStatus._();
    if (status != null) result.status = status;
    return result;
  }

  WakeWordStatus._();

  factory WakeWordStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WakeWordStatus()..mergeFromBuffer(data, registry);
  factory WakeWordStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WakeWordStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WakeWordStatus',
      createEmptyInstance: WakeWordStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WakeWordStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WakeWordStatus copyWith(void Function(WakeWordStatus) updates) =>
      super.copyWith((message) => updates(message as WakeWordStatus))
          as WakeWordStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WakeWordStatus() / WakeWordStatus.new instead')
  static WakeWordStatus create() => WakeWordStatus._();
  static $pb.GeneratedMessage $_createMessage() => WakeWordStatus._();
  @$core.override
  WakeWordStatus createEmptyInstance() => WakeWordStatus._();
  @$core.pragma('dart2js:noInline')
  static WakeWordStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WakeWordStatus>(
          WakeWordStatus.$_createMessage);
  static WakeWordStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get status => $_getBF(0);
  @$pb.TagNumber(1)
  set status($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class S_RecognizeVoiceControl extends $pb.GeneratedMessage {
  factory S_RecognizeVoiceControl({
    VoiceAudio? audioStream,
    NLUModel? nluModel,
    $core.String? streamId,
    STTFramework? sttFramework,
  }) {
    final result = S_RecognizeVoiceControl._();
    if (audioStream != null) result.audioStream = audioStream;
    if (nluModel != null) result.nluModel = nluModel;
    if (streamId != null) result.streamId = streamId;
    if (sttFramework != null) result.sttFramework = sttFramework;
    return result;
  }

  S_RecognizeVoiceControl._();

  factory S_RecognizeVoiceControl.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      S_RecognizeVoiceControl()..mergeFromBuffer(data, registry);
  factory S_RecognizeVoiceControl.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      S_RecognizeVoiceControl()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'S_RecognizeVoiceControl',
      createEmptyInstance: S_RecognizeVoiceControl.$_createMessage)
    ..aOM<VoiceAudio>(1, _omitFieldNames ? '' : 'audioStream',
        subBuilder: VoiceAudio.$_createMessage)
    ..aE<NLUModel>(2, _omitFieldNames ? '' : 'nluModel',
        enumValues: NLUModel.values)
    ..aOS(3, _omitFieldNames ? '' : 'streamId')
    ..aE<STTFramework>(4, _omitFieldNames ? '' : 'sttFramework',
        enumValues: STTFramework.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  S_RecognizeVoiceControl clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  S_RecognizeVoiceControl copyWith(
          void Function(S_RecognizeVoiceControl) updates) =>
      super.copyWith((message) => updates(message as S_RecognizeVoiceControl))
          as S_RecognizeVoiceControl;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use S_RecognizeVoiceControl() / S_RecognizeVoiceControl.new instead')
  static S_RecognizeVoiceControl create() => S_RecognizeVoiceControl._();
  static $pb.GeneratedMessage $_createMessage() => S_RecognizeVoiceControl._();
  @$core.override
  S_RecognizeVoiceControl createEmptyInstance() => S_RecognizeVoiceControl._();
  @$core.pragma('dart2js:noInline')
  static S_RecognizeVoiceControl getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<S_RecognizeVoiceControl>(
          S_RecognizeVoiceControl.$_createMessage);
  static S_RecognizeVoiceControl? _defaultInstance;

  @$pb.TagNumber(1)
  VoiceAudio get audioStream => $_getN(0);
  @$pb.TagNumber(1)
  set audioStream(VoiceAudio value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAudioStream() => $_has(0);
  @$pb.TagNumber(1)
  void clearAudioStream() => $_clearField(1);
  @$pb.TagNumber(1)
  VoiceAudio ensureAudioStream() => $_ensure(0);

  @$pb.TagNumber(2)
  NLUModel get nluModel => $_getN(1);
  @$pb.TagNumber(2)
  set nluModel(NLUModel value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasNluModel() => $_has(1);
  @$pb.TagNumber(2)
  void clearNluModel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get streamId => $_getSZ(2);
  @$pb.TagNumber(3)
  set streamId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStreamId() => $_has(2);
  @$pb.TagNumber(3)
  void clearStreamId() => $_clearField(3);

  @$pb.TagNumber(4)
  STTFramework get sttFramework => $_getN(3);
  @$pb.TagNumber(4)
  set sttFramework(STTFramework value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasSttFramework() => $_has(3);
  @$pb.TagNumber(4)
  void clearSttFramework() => $_clearField(4);
}

class RecognizeVoiceControl extends $pb.GeneratedMessage {
  factory RecognizeVoiceControl({
    RecordAction? action,
    NLUModel? nluModel,
    RecordMode? recordMode,
    $core.String? streamId,
    STTFramework? sttFramework,
    OnlineMode? onlineMode,
  }) {
    final result = RecognizeVoiceControl._();
    if (action != null) result.action = action;
    if (nluModel != null) result.nluModel = nluModel;
    if (recordMode != null) result.recordMode = recordMode;
    if (streamId != null) result.streamId = streamId;
    if (sttFramework != null) result.sttFramework = sttFramework;
    if (onlineMode != null) result.onlineMode = onlineMode;
    return result;
  }

  RecognizeVoiceControl._();

  factory RecognizeVoiceControl.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecognizeVoiceControl()..mergeFromBuffer(data, registry);
  factory RecognizeVoiceControl.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecognizeVoiceControl()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecognizeVoiceControl',
      createEmptyInstance: RecognizeVoiceControl.$_createMessage)
    ..aE<RecordAction>(1, _omitFieldNames ? '' : 'action',
        enumValues: RecordAction.values)
    ..aE<NLUModel>(2, _omitFieldNames ? '' : 'nluModel',
        enumValues: NLUModel.values)
    ..aE<RecordMode>(3, _omitFieldNames ? '' : 'recordMode',
        enumValues: RecordMode.values)
    ..aOS(4, _omitFieldNames ? '' : 'streamId')
    ..aE<STTFramework>(5, _omitFieldNames ? '' : 'sttFramework',
        enumValues: STTFramework.values)
    ..aE<OnlineMode>(6, _omitFieldNames ? '' : 'onlineMode',
        enumValues: OnlineMode.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecognizeVoiceControl clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecognizeVoiceControl copyWith(
          void Function(RecognizeVoiceControl) updates) =>
      super.copyWith((message) => updates(message as RecognizeVoiceControl))
          as RecognizeVoiceControl;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecognizeVoiceControl() / RecognizeVoiceControl.new instead')
  static RecognizeVoiceControl create() => RecognizeVoiceControl._();
  static $pb.GeneratedMessage $_createMessage() => RecognizeVoiceControl._();
  @$core.override
  RecognizeVoiceControl createEmptyInstance() => RecognizeVoiceControl._();
  @$core.pragma('dart2js:noInline')
  static RecognizeVoiceControl getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecognizeVoiceControl>(
          RecognizeVoiceControl.$_createMessage);
  static RecognizeVoiceControl? _defaultInstance;

  @$pb.TagNumber(1)
  RecordAction get action => $_getN(0);
  @$pb.TagNumber(1)
  set action(RecordAction value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAction() => $_has(0);
  @$pb.TagNumber(1)
  void clearAction() => $_clearField(1);

  @$pb.TagNumber(2)
  NLUModel get nluModel => $_getN(1);
  @$pb.TagNumber(2)
  set nluModel(NLUModel value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasNluModel() => $_has(1);
  @$pb.TagNumber(2)
  void clearNluModel() => $_clearField(2);

  @$pb.TagNumber(3)
  RecordMode get recordMode => $_getN(2);
  @$pb.TagNumber(3)
  set recordMode(RecordMode value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasRecordMode() => $_has(2);
  @$pb.TagNumber(3)
  void clearRecordMode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get streamId => $_getSZ(3);
  @$pb.TagNumber(4)
  set streamId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStreamId() => $_has(3);
  @$pb.TagNumber(4)
  void clearStreamId() => $_clearField(4);

  @$pb.TagNumber(5)
  STTFramework get sttFramework => $_getN(4);
  @$pb.TagNumber(5)
  set sttFramework(STTFramework value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasSttFramework() => $_has(4);
  @$pb.TagNumber(5)
  void clearSttFramework() => $_clearField(5);

  @$pb.TagNumber(6)
  OnlineMode get onlineMode => $_getN(5);
  @$pb.TagNumber(6)
  set onlineMode(OnlineMode value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasOnlineMode() => $_has(5);
  @$pb.TagNumber(6)
  void clearOnlineMode() => $_clearField(6);
}

class RecognizeTextControl extends $pb.GeneratedMessage {
  factory RecognizeTextControl({
    $core.String? textCommand,
    NLUModel? nluModel,
  }) {
    final result = RecognizeTextControl._();
    if (textCommand != null) result.textCommand = textCommand;
    if (nluModel != null) result.nluModel = nluModel;
    return result;
  }

  RecognizeTextControl._();

  factory RecognizeTextControl.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecognizeTextControl()..mergeFromBuffer(data, registry);
  factory RecognizeTextControl.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecognizeTextControl()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecognizeTextControl',
      createEmptyInstance: RecognizeTextControl.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'textCommand')
    ..aE<NLUModel>(2, _omitFieldNames ? '' : 'nluModel',
        enumValues: NLUModel.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecognizeTextControl clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecognizeTextControl copyWith(void Function(RecognizeTextControl) updates) =>
      super.copyWith((message) => updates(message as RecognizeTextControl))
          as RecognizeTextControl;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecognizeTextControl() / RecognizeTextControl.new instead')
  static RecognizeTextControl create() => RecognizeTextControl._();
  static $pb.GeneratedMessage $_createMessage() => RecognizeTextControl._();
  @$core.override
  RecognizeTextControl createEmptyInstance() => RecognizeTextControl._();
  @$core.pragma('dart2js:noInline')
  static RecognizeTextControl getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecognizeTextControl>(
          RecognizeTextControl.$_createMessage);
  static RecognizeTextControl? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get textCommand => $_getSZ(0);
  @$pb.TagNumber(1)
  set textCommand($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTextCommand() => $_has(0);
  @$pb.TagNumber(1)
  void clearTextCommand() => $_clearField(1);

  @$pb.TagNumber(2)
  NLUModel get nluModel => $_getN(1);
  @$pb.TagNumber(2)
  set nluModel(NLUModel value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasNluModel() => $_has(1);
  @$pb.TagNumber(2)
  void clearNluModel() => $_clearField(2);
}

class IntentSlot extends $pb.GeneratedMessage {
  factory IntentSlot({
    $core.String? name,
    $core.String? value,
  }) {
    final result = IntentSlot._();
    if (name != null) result.name = name;
    if (value != null) result.value = value;
    return result;
  }

  IntentSlot._();

  factory IntentSlot.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IntentSlot()..mergeFromBuffer(data, registry);
  factory IntentSlot.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IntentSlot()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IntentSlot',
      createEmptyInstance: IntentSlot.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'value')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IntentSlot clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IntentSlot copyWith(void Function(IntentSlot) updates) =>
      super.copyWith((message) => updates(message as IntentSlot)) as IntentSlot;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IntentSlot() / IntentSlot.new instead')
  static IntentSlot create() => IntentSlot._();
  static $pb.GeneratedMessage $_createMessage() => IntentSlot._();
  @$core.override
  IntentSlot createEmptyInstance() => IntentSlot._();
  @$core.pragma('dart2js:noInline')
  static IntentSlot getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IntentSlot>(IntentSlot.$_createMessage);
  static IntentSlot? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get value => $_getSZ(1);
  @$pb.TagNumber(2)
  set value($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);
}

class RecognizeResult extends $pb.GeneratedMessage {
  factory RecognizeResult({
    $core.String? command,
    $core.String? intent,
    $core.Iterable<IntentSlot>? intentSlots,
    $core.String? streamId,
    RecognizeStatusType? status,
  }) {
    final result = RecognizeResult._();
    if (command != null) result.command = command;
    if (intent != null) result.intent = intent;
    if (intentSlots != null) result.intentSlots.addAll(intentSlots);
    if (streamId != null) result.streamId = streamId;
    if (status != null) result.status = status;
    return result;
  }

  RecognizeResult._();

  factory RecognizeResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecognizeResult()..mergeFromBuffer(data, registry);
  factory RecognizeResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecognizeResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecognizeResult',
      createEmptyInstance: RecognizeResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'command')
    ..aOS(2, _omitFieldNames ? '' : 'intent')
    ..pPM<IntentSlot>(3, _omitFieldNames ? '' : 'intentSlots',
        subBuilder: IntentSlot.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'streamId')
    ..aE<RecognizeStatusType>(5, _omitFieldNames ? '' : 'status',
        enumValues: RecognizeStatusType.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecognizeResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecognizeResult copyWith(void Function(RecognizeResult) updates) =>
      super.copyWith((message) => updates(message as RecognizeResult))
          as RecognizeResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RecognizeResult() / RecognizeResult.new instead')
  static RecognizeResult create() => RecognizeResult._();
  static $pb.GeneratedMessage $_createMessage() => RecognizeResult._();
  @$core.override
  RecognizeResult createEmptyInstance() => RecognizeResult._();
  @$core.pragma('dart2js:noInline')
  static RecognizeResult getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RecognizeResult>(
          RecognizeResult.$_createMessage);
  static RecognizeResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get command => $_getSZ(0);
  @$pb.TagNumber(1)
  set command($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommand() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommand() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get intent => $_getSZ(1);
  @$pb.TagNumber(2)
  set intent($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIntent() => $_has(1);
  @$pb.TagNumber(2)
  void clearIntent() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<IntentSlot> get intentSlots => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get streamId => $_getSZ(3);
  @$pb.TagNumber(4)
  set streamId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStreamId() => $_has(3);
  @$pb.TagNumber(4)
  void clearStreamId() => $_clearField(4);

  @$pb.TagNumber(5)
  RecognizeStatusType get status => $_getN(4);
  @$pb.TagNumber(5)
  set status(RecognizeStatusType value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);
}

class ExecuteInput extends $pb.GeneratedMessage {
  factory ExecuteInput({
    $core.String? intent,
    $core.Iterable<IntentSlot>? intentSlots,
  }) {
    final result = ExecuteInput._();
    if (intent != null) result.intent = intent;
    if (intentSlots != null) result.intentSlots.addAll(intentSlots);
    return result;
  }

  ExecuteInput._();

  factory ExecuteInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExecuteInput()..mergeFromBuffer(data, registry);
  factory ExecuteInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExecuteInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExecuteInput',
      createEmptyInstance: ExecuteInput.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'intent')
    ..pPM<IntentSlot>(2, _omitFieldNames ? '' : 'intentSlots',
        subBuilder: IntentSlot.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExecuteInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExecuteInput copyWith(void Function(ExecuteInput) updates) =>
      super.copyWith((message) => updates(message as ExecuteInput))
          as ExecuteInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExecuteInput() / ExecuteInput.new instead')
  static ExecuteInput create() => ExecuteInput._();
  static $pb.GeneratedMessage $_createMessage() => ExecuteInput._();
  @$core.override
  ExecuteInput createEmptyInstance() => ExecuteInput._();
  @$core.pragma('dart2js:noInline')
  static ExecuteInput getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExecuteInput>(
          ExecuteInput.$_createMessage);
  static ExecuteInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get intent => $_getSZ(0);
  @$pb.TagNumber(1)
  set intent($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIntent() => $_has(0);
  @$pb.TagNumber(1)
  void clearIntent() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<IntentSlot> get intentSlots => $_getList(1);
}

class ExecuteResult extends $pb.GeneratedMessage {
  factory ExecuteResult({
    $core.String? response,
    ExecuteStatusType? status,
  }) {
    final result = ExecuteResult._();
    if (response != null) result.response = response;
    if (status != null) result.status = status;
    return result;
  }

  ExecuteResult._();

  factory ExecuteResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExecuteResult()..mergeFromBuffer(data, registry);
  factory ExecuteResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExecuteResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExecuteResult',
      createEmptyInstance: ExecuteResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'response')
    ..aE<ExecuteStatusType>(2, _omitFieldNames ? '' : 'status',
        enumValues: ExecuteStatusType.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExecuteResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExecuteResult copyWith(void Function(ExecuteResult) updates) =>
      super.copyWith((message) => updates(message as ExecuteResult))
          as ExecuteResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExecuteResult() / ExecuteResult.new instead')
  static ExecuteResult create() => ExecuteResult._();
  static $pb.GeneratedMessage $_createMessage() => ExecuteResult._();
  @$core.override
  ExecuteResult createEmptyInstance() => ExecuteResult._();
  @$core.pragma('dart2js:noInline')
  static ExecuteResult getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExecuteResult>(
          ExecuteResult.$_createMessage);
  static ExecuteResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get response => $_getSZ(0);
  @$pb.TagNumber(1)
  set response($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResponse() => $_has(0);
  @$pb.TagNumber(1)
  void clearResponse() => $_clearField(1);

  @$pb.TagNumber(2)
  ExecuteStatusType get status => $_getN(1);
  @$pb.TagNumber(2)
  set status(ExecuteStatusType value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
