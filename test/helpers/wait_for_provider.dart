import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> waitForProvider<T>(ProviderContainer container,
    ProviderListenable<T> provider, bool Function(T) ready) async {
  if (ready(container.read(provider))) return;
  final done = Completer<void>();
  final subscription = container.listen(provider, (_, next) {
    if (ready(next) && !done.isCompleted) done.complete();
  });
  try {
    await done.future.timeout(const Duration(seconds: 10));
  } finally {
    subscription.close();
  }
}
