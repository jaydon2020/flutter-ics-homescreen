import 'dart:async';
import 'dart:io';

/// Own the speech process so Stop cannot interrupt another application.
/// Message content goes through stdin, never command-line arguments.
class MessageSpeech {
  MessageSpeech({Future<Process> Function(String, List<String>)? start})
      : _start = start ?? Process.start;
  final Future<Process> Function(String, List<String>) _start;
  Process? _process;
  int _generation = 0;

  Future<void> read(String text) async {
    if (text.trim().isEmpty || text.length > 4000) {
      throw ArgumentError('Unsupported message length');
    }
    final stopped = stop();
    final generation = _generation;
    await stopped;
    if (generation != _generation) return;
    final process = await _start('espeak-ng', ['--stdin']);
    if (generation != _generation) {
      process.kill();
      await process.stdin.close();
      await Future.wait(
          [process.stdout.drain<void>(), process.stderr.drain<void>()]);
      return;
    }
    _process = process;
    final output = process.stdout.drain<void>();
    final errors = process.stderr.drain<void>();
    try {
      process.stdin.writeln(text);
      await process.stdin.close();
      final code = await process.exitCode.timeout(const Duration(minutes: 2));
      await Future.wait([output, errors]);
      if (code != 0 && generation == _generation) {
        throw StateError('Speech engine is unavailable');
      }
    } finally {
      if (_process == process) {
        _process = null;
        process.kill();
      }
    }
  }

  Future<void> stop() async {
    ++_generation;
    final process = _process;
    _process = null;
    if (process == null) return;
    process.kill();
    try {
      await process.exitCode.timeout(const Duration(seconds: 2));
    } on TimeoutException {
      process.kill(ProcessSignal.sigkill);
    }
  }
}
