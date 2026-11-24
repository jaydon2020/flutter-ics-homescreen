// This is a generated file - do not edit.
//
// Generated from applauncher.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'applauncher.pb.dart' as $0;

export 'applauncher.pb.dart';

@$pb.GrpcServiceName('automotivegradelinux.AppLauncher')
class AppLauncherClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  AppLauncherClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.StartResponse> startApplication(
    $0.StartRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$startApplication, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListResponse> listApplications(
    $0.ListRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listApplications, request, options: options);
  }

  $grpc.ResponseStream<$0.StatusResponse> getStatusEvents(
    $0.StatusRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$getStatusEvents, $async.Stream.fromIterable([request]),
        options: options);
  }

  // method descriptors

  static final _$startApplication =
      $grpc.ClientMethod<$0.StartRequest, $0.StartResponse>(
          '/automotivegradelinux.AppLauncher/StartApplication',
          ($0.StartRequest value) => value.writeToBuffer(),
          $0.StartResponse.fromBuffer);
  static final _$listApplications =
      $grpc.ClientMethod<$0.ListRequest, $0.ListResponse>(
          '/automotivegradelinux.AppLauncher/ListApplications',
          ($0.ListRequest value) => value.writeToBuffer(),
          $0.ListResponse.fromBuffer);
  static final _$getStatusEvents =
      $grpc.ClientMethod<$0.StatusRequest, $0.StatusResponse>(
          '/automotivegradelinux.AppLauncher/GetStatusEvents',
          ($0.StatusRequest value) => value.writeToBuffer(),
          $0.StatusResponse.fromBuffer);
}

@$pb.GrpcServiceName('automotivegradelinux.AppLauncher')
abstract class AppLauncherServiceBase extends $grpc.Service {
  $core.String get $name => 'automotivegradelinux.AppLauncher';

  AppLauncherServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.StartRequest, $0.StartResponse>(
        'StartApplication',
        startApplication_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.StartRequest.fromBuffer(value),
        ($0.StartResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListRequest, $0.ListResponse>(
        'ListApplications',
        listApplications_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ListRequest.fromBuffer(value),
        ($0.ListResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.StatusRequest, $0.StatusResponse>(
        'GetStatusEvents',
        getStatusEvents_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.StatusRequest.fromBuffer(value),
        ($0.StatusResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.StartResponse> startApplication_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.StartRequest> $request) async {
    return startApplication($call, await $request);
  }

  $async.Future<$0.StartResponse> startApplication(
      $grpc.ServiceCall call, $0.StartRequest request);

  $async.Future<$0.ListResponse> listApplications_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.ListRequest> $request) async {
    return listApplications($call, await $request);
  }

  $async.Future<$0.ListResponse> listApplications(
      $grpc.ServiceCall call, $0.ListRequest request);

  $async.Stream<$0.StatusResponse> getStatusEvents_Pre($grpc.ServiceCall $call,
      $async.Future<$0.StatusRequest> $request) async* {
    yield* getStatusEvents($call, await $request);
  }

  $async.Stream<$0.StatusResponse> getStatusEvents(
      $grpc.ServiceCall call, $0.StatusRequest request);
}
