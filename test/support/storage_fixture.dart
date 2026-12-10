import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/data/data_providers/storage_client.dart';
import 'package:flutter_ics_homescreen/data/data_providers/val_client.dart';
import 'package:protos/storage-api.dart' as api;

class _Val extends Fake implements ValClient {
  @override
  void setDistanceUnit(DistanceUnit unit) {}
  @override
  void setTemperatureUnit(TemperatureUnit unit) {}
  @override
  void setPressureUnit(PressureUnit unit) {}
}

/// Exercises the real storage client against an isolated, in-process gRPC server.
class StorageFixture {
  final server = api.Server.create(services: [_Database()]);
  final _containers = <ProviderContainer>[];

  Future<ProviderContainer> start() async {
    await server.serve(address: InternetAddress.loopbackIPv4, port: 0);
    return createContainer();
  }

  Future<ProviderContainer> createContainer() async {
    final container = ProviderContainer(overrides: [
      storageClientProvider.overrideWith((ref) => StorageClient(
          config: StorageConfig(hostname: '127.0.0.1', port: server.port!),
          ref: ref)),
      valClientProvider.overrideWithValue(_Val()),
    ]);
    _containers.add(container);
    await container
        .read(storageClientProvider)
        .read(api.Key(key: 'fixture-ready'));
    return container;
  }

  Future<ProviderContainer> restart(ProviderContainer container) async {
    await container.read(storageClientProvider).channel.shutdown();
    container.dispose();
    _containers.remove(container);
    return createContainer();
  }

  Future<void> close() async {
    for (final container in _containers) {
      await container.read(storageClientProvider).channel.shutdown();
      container.dispose();
    }
    await server.shutdown();
  }
}

class _Database extends api.DatabaseServiceBase {
  final _spaces = <String, Map<String, String>>{};
  Map<String, String> _space(String namespace) =>
      _spaces.putIfAbsent(namespace, () => {});
  @override
  Future<api.StandardResponse> destroyDB(
      api.ServiceCall call, api.DestroyArguments request) async {
    _spaces.clear();
    return api.StandardResponse(success: true);
  }

  @override
  Future<api.StandardResponse> write(
      api.ServiceCall call, api.KeyValue request) async {
    if (request.key.isEmpty) {
      return api.StandardResponse(
          success: false,
          message:
              "Error when trying to write key '' and value '${request.value}': Key cannot be empty string.");
    }
    _space(request.namespace)[request.key] = request.value;
    return api.StandardResponse(success: true);
  }

  @override
  Future<api.ReadResponse> read(api.ServiceCall call, api.Key request) async {
    final value = _space(request.namespace)[request.key];
    return api.ReadResponse(success: value != null, result: value ?? '');
  }

  @override
  Future<api.StandardResponse> delete(
      api.ServiceCall call, api.Key request) async {
    final value = _space(request.namespace).remove(request.key);
    return api.StandardResponse(
        success: value != null,
        message: value == null
            ? "Key '${request.key}' does not exist in namespace '${request.namespace}'!"
            : '');
  }

  @override
  Future<api.ListResponse> search(
          api.ServiceCall call, api.Key request) async =>
      api.ListResponse(
          success: true,
          result: _space(request.namespace)
              .keys
              .where((key) => key.contains(request.key))
              .toList()
            ..sort());
  @override
  Future<api.StandardResponse> deleteNodes(
      api.ServiceCall call, api.Key request) async {
    if (request.key.isEmpty) return api.StandardResponse(success: false);
    _space(request.namespace).removeWhere(
        (key, _) => key == request.key || key.startsWith('${request.key}.'));
    return api.StandardResponse(success: true);
  }

  @override
  Future<api.ListResponse> listNodes(
      api.ServiceCall call, api.SubtreeInfo request) async {
    if (request.layers < 0) return api.ListResponse(success: false);
    final keys = _space(request.namespace)
        .keys
        .where((key) =>
            request.node.isEmpty ||
            key == request.node ||
            key.startsWith('${request.node}.'))
        .toList();
    if (keys.isEmpty) return api.ListResponse(success: false);
    if (request.layers == 0) {
      return api.ListResponse(success: true, result: keys..sort());
    }
    final depth = (request.node.isEmpty ? 0 : request.node.split('.').length) +
        request.layers;
    final nodes = keys
        .where((key) => key.split('.').length > depth)
        .map((key) => key.split('.').take(depth).join('.'))
        .toSet()
        .toList()
      ..sort();
    return api.ListResponse(success: true, result: nodes);
  }
}
