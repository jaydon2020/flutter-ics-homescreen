// This is a generated file - do not edit.
//
// Generated from agl_shell.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use activateRequestDescriptor instead')
const ActivateRequest$json = {
  '1': 'ActivateRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
    {'1': 'output_name', '3': 2, '4': 1, '5': 9, '10': 'outputName'},
  ],
};

/// Descriptor for `ActivateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activateRequestDescriptor = $convert.base64Decode(
    'Cg9BY3RpdmF0ZVJlcXVlc3QSFQoGYXBwX2lkGAEgASgJUgVhcHBJZBIfCgtvdXRwdXRfbmFtZR'
    'gCIAEoCVIKb3V0cHV0TmFtZQ==');

@$core.Deprecated('Use activateResponseDescriptor instead')
const ActivateResponse$json = {
  '1': 'ActivateResponse',
};

/// Descriptor for `ActivateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activateResponseDescriptor =
    $convert.base64Decode('ChBBY3RpdmF0ZVJlc3BvbnNl');

@$core.Deprecated('Use deactivateRequestDescriptor instead')
const DeactivateRequest$json = {
  '1': 'DeactivateRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
  ],
};

/// Descriptor for `DeactivateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deactivateRequestDescriptor = $convert
    .base64Decode('ChFEZWFjdGl2YXRlUmVxdWVzdBIVCgZhcHBfaWQYASABKAlSBWFwcElk');

@$core.Deprecated('Use deactivateResponseDescriptor instead')
const DeactivateResponse$json = {
  '1': 'DeactivateResponse',
};

/// Descriptor for `DeactivateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deactivateResponseDescriptor =
    $convert.base64Decode('ChJEZWFjdGl2YXRlUmVzcG9uc2U=');

@$core.Deprecated('Use splitRequestDescriptor instead')
const SplitRequest$json = {
  '1': 'SplitRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
    {'1': 'tile_orientation', '3': 2, '4': 1, '5': 5, '10': 'tileOrientation'},
    {'1': 'width', '3': 3, '4': 1, '5': 5, '10': 'width'},
    {'1': 'sticky', '3': 4, '4': 1, '5': 5, '10': 'sticky'},
    {'1': 'output_name', '3': 5, '4': 1, '5': 9, '10': 'outputName'},
  ],
};

/// Descriptor for `SplitRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List splitRequestDescriptor = $convert.base64Decode(
    'CgxTcGxpdFJlcXVlc3QSFQoGYXBwX2lkGAEgASgJUgVhcHBJZBIpChB0aWxlX29yaWVudGF0aW'
    '9uGAIgASgFUg90aWxlT3JpZW50YXRpb24SFAoFd2lkdGgYAyABKAVSBXdpZHRoEhYKBnN0aWNr'
    'eRgEIAEoBVIGc3RpY2t5Eh8KC291dHB1dF9uYW1lGAUgASgJUgpvdXRwdXROYW1l');

@$core.Deprecated('Use splitResponseDescriptor instead')
const SplitResponse$json = {
  '1': 'SplitResponse',
};

/// Descriptor for `SplitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List splitResponseDescriptor =
    $convert.base64Decode('Cg1TcGxpdFJlc3BvbnNl');

@$core.Deprecated('Use floatRequestDescriptor instead')
const FloatRequest$json = {
  '1': 'FloatRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
    {'1': 'x_pos', '3': 2, '4': 1, '5': 5, '10': 'xPos'},
    {'1': 'y_pos', '3': 3, '4': 1, '5': 5, '10': 'yPos'},
  ],
};

/// Descriptor for `FloatRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List floatRequestDescriptor = $convert.base64Decode(
    'CgxGbG9hdFJlcXVlc3QSFQoGYXBwX2lkGAEgASgJUgVhcHBJZBITCgV4X3BvcxgCIAEoBVIEeF'
    'BvcxITCgV5X3BvcxgDIAEoBVIEeVBvcw==');

@$core.Deprecated('Use floatResponseDescriptor instead')
const FloatResponse$json = {
  '1': 'FloatResponse',
};

/// Descriptor for `FloatResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List floatResponseDescriptor =
    $convert.base64Decode('Cg1GbG9hdFJlc3BvbnNl');

@$core.Deprecated('Use appStateRequestDescriptor instead')
const AppStateRequest$json = {
  '1': 'AppStateRequest',
};

/// Descriptor for `AppStateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appStateRequestDescriptor =
    $convert.base64Decode('Cg9BcHBTdGF0ZVJlcXVlc3Q=');

@$core.Deprecated('Use appStateResponseDescriptor instead')
const AppStateResponse$json = {
  '1': 'AppStateResponse',
  '2': [
    {'1': 'state', '3': 1, '4': 1, '5': 5, '10': 'state'},
    {'1': 'app_id', '3': 2, '4': 1, '5': 9, '10': 'appId'},
  ],
};

/// Descriptor for `AppStateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appStateResponseDescriptor = $convert.base64Decode(
    'ChBBcHBTdGF0ZVJlc3BvbnNlEhQKBXN0YXRlGAEgASgFUgVzdGF0ZRIVCgZhcHBfaWQYAiABKA'
    'lSBWFwcElk');

@$core.Deprecated('Use outputRequestDescriptor instead')
const OutputRequest$json = {
  '1': 'OutputRequest',
};

/// Descriptor for `OutputRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List outputRequestDescriptor =
    $convert.base64Decode('Cg1PdXRwdXRSZXF1ZXN0');

@$core.Deprecated('Use outputResponseDescriptor instead')
const OutputResponse$json = {
  '1': 'OutputResponse',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `OutputResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List outputResponseDescriptor =
    $convert.base64Decode('Cg5PdXRwdXRSZXNwb25zZRISCgRuYW1lGAEgASgJUgRuYW1l');

@$core.Deprecated('Use listOutputResponseDescriptor instead')
const ListOutputResponse$json = {
  '1': 'ListOutputResponse',
  '2': [
    {
      '1': 'outputs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.agl_shell_ipc.OutputResponse',
      '10': 'outputs'
    },
  ],
};

/// Descriptor for `ListOutputResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listOutputResponseDescriptor = $convert.base64Decode(
    'ChJMaXN0T3V0cHV0UmVzcG9uc2USNwoHb3V0cHV0cxgBIAMoCzIdLmFnbF9zaGVsbF9pcGMuT3'
    'V0cHV0UmVzcG9uc2VSB291dHB1dHM=');

@$core.Deprecated('Use normalRequestDescriptor instead')
const NormalRequest$json = {
  '1': 'NormalRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
  ],
};

/// Descriptor for `NormalRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List normalRequestDescriptor = $convert
    .base64Decode('Cg1Ob3JtYWxSZXF1ZXN0EhUKBmFwcF9pZBgBIAEoCVIFYXBwSWQ=');

@$core.Deprecated('Use normalResponseDescriptor instead')
const NormalResponse$json = {
  '1': 'NormalResponse',
};

/// Descriptor for `NormalResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List normalResponseDescriptor =
    $convert.base64Decode('Cg5Ob3JtYWxSZXNwb25zZQ==');

@$core.Deprecated('Use fullscreenRequestDescriptor instead')
const FullscreenRequest$json = {
  '1': 'FullscreenRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
  ],
};

/// Descriptor for `FullscreenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fullscreenRequestDescriptor = $convert
    .base64Decode('ChFGdWxsc2NyZWVuUmVxdWVzdBIVCgZhcHBfaWQYASABKAlSBWFwcElk');

@$core.Deprecated('Use fullscreenResponseDescriptor instead')
const FullscreenResponse$json = {
  '1': 'FullscreenResponse',
};

/// Descriptor for `FullscreenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fullscreenResponseDescriptor =
    $convert.base64Decode('ChJGdWxsc2NyZWVuUmVzcG9uc2U=');

@$core.Deprecated('Use appOnOutputRequestDescriptor instead')
const AppOnOutputRequest$json = {
  '1': 'AppOnOutputRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
    {'1': 'output', '3': 2, '4': 1, '5': 9, '10': 'output'},
  ],
};

/// Descriptor for `AppOnOutputRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appOnOutputRequestDescriptor = $convert.base64Decode(
    'ChJBcHBPbk91dHB1dFJlcXVlc3QSFQoGYXBwX2lkGAEgASgJUgVhcHBJZBIWCgZvdXRwdXQYAi'
    'ABKAlSBm91dHB1dA==');

@$core.Deprecated('Use appOnOutputResponseDescriptor instead')
const AppOnOutputResponse$json = {
  '1': 'AppOnOutputResponse',
};

/// Descriptor for `AppOnOutputResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appOnOutputResponseDescriptor =
    $convert.base64Decode('ChNBcHBPbk91dHB1dFJlc3BvbnNl');

@$core.Deprecated('Use appPositionRequestDescriptor instead')
const AppPositionRequest$json = {
  '1': 'AppPositionRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
    {'1': 'x', '3': 2, '4': 1, '5': 5, '10': 'x'},
    {'1': 'y', '3': 3, '4': 1, '5': 5, '10': 'y'},
  ],
};

/// Descriptor for `AppPositionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appPositionRequestDescriptor = $convert.base64Decode(
    'ChJBcHBQb3NpdGlvblJlcXVlc3QSFQoGYXBwX2lkGAEgASgJUgVhcHBJZBIMCgF4GAIgASgFUg'
    'F4EgwKAXkYAyABKAVSAXk=');

@$core.Deprecated('Use appPositionResponseDescriptor instead')
const AppPositionResponse$json = {
  '1': 'AppPositionResponse',
};

/// Descriptor for `AppPositionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appPositionResponseDescriptor =
    $convert.base64Decode('ChNBcHBQb3NpdGlvblJlc3BvbnNl');

@$core.Deprecated('Use appScaleRequestDescriptor instead')
const AppScaleRequest$json = {
  '1': 'AppScaleRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
    {'1': 'width', '3': 2, '4': 1, '5': 5, '10': 'width'},
    {'1': 'height', '3': 3, '4': 1, '5': 5, '10': 'height'},
  ],
};

/// Descriptor for `AppScaleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appScaleRequestDescriptor = $convert.base64Decode(
    'Cg9BcHBTY2FsZVJlcXVlc3QSFQoGYXBwX2lkGAEgASgJUgVhcHBJZBIUCgV3aWR0aBgCIAEoBV'
    'IFd2lkdGgSFgoGaGVpZ2h0GAMgASgFUgZoZWlnaHQ=');

@$core.Deprecated('Use appScaleResponseDescriptor instead')
const AppScaleResponse$json = {
  '1': 'AppScaleResponse',
};

/// Descriptor for `AppScaleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appScaleResponseDescriptor =
    $convert.base64Decode('ChBBcHBTY2FsZVJlc3BvbnNl');

@$core.Deprecated('Use getAppOutputsRequestDescriptor instead')
const GetAppOutputsRequest$json = {
  '1': 'GetAppOutputsRequest',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
  ],
};

/// Descriptor for `GetAppOutputsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAppOutputsRequestDescriptor =
    $convert.base64Decode(
        'ChRHZXRBcHBPdXRwdXRzUmVxdWVzdBIVCgZhcHBfaWQYASABKAlSBWFwcElk');

@$core.Deprecated('Use getAppOutputsResponseDescriptor instead')
const GetAppOutputsResponse$json = {
  '1': 'GetAppOutputsResponse',
};

/// Descriptor for `GetAppOutputsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAppOutputsResponseDescriptor =
    $convert.base64Decode('ChVHZXRBcHBPdXRwdXRzUmVzcG9uc2U=');

@$core.Deprecated('Use appOutputsRequestDescriptor instead')
const AppOutputsRequest$json = {
  '1': 'AppOutputsRequest',
};

/// Descriptor for `AppOutputsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appOutputsRequestDescriptor =
    $convert.base64Decode('ChFBcHBPdXRwdXRzUmVxdWVzdA==');

@$core.Deprecated('Use appOutputsResponseDescriptor instead')
const AppOutputsResponse$json = {
  '1': 'AppOutputsResponse',
  '2': [
    {'1': 'app_id', '3': 1, '4': 1, '5': 9, '10': 'appId'},
    {'1': 'output_name', '3': 2, '4': 1, '5': 9, '10': 'outputName'},
  ],
};

/// Descriptor for `AppOutputsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appOutputsResponseDescriptor = $convert.base64Decode(
    'ChJBcHBPdXRwdXRzUmVzcG9uc2USFQoGYXBwX2lkGAEgASgJUgVhcHBJZBIfCgtvdXRwdXRfbm'
    'FtZRgCIAEoCVIKb3V0cHV0TmFtZQ==');
