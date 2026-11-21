import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Input/output boundary for terminal menus.
///
/// Inject a fake implementation to test navigation without interactive stdin.
abstract interface class RemVibeCliTerminal {
  Future<String?> readLine(String prompt);
  void writeLine(String text);
}

/// Standard terminal backed by stdin and stdout.
final class RemVibeCliStdTerminal implements RemVibeCliTerminal {
  const RemVibeCliStdTerminal();

  @override
  Future<String?> readLine(String prompt) async {
    stdout.write(prompt);
    return stdin.readLineSync();
  }

  @override
  void writeLine(String text) => stdout.writeln(text);
}

/// Nonblocking, single-owner stdin reader. Networking callbacks continue to
/// run while menu input is pending. Child terminal actions use context.ask()
/// so the same iterator owns stdin without competing subscriptions.
final class RemVibeCliAsyncTerminal implements RemVibeCliTerminal {
  RemVibeCliAsyncTerminal({Stream<String>? inputLines})
      : _input = StreamIterator<String>(
          inputLines ?? stdin.transform(utf8.decoder).transform(const LineSplitter()),
        );

  final StreamIterator<String> _input;

  @override
  Future<String?> readLine(String prompt) async {
    stdout.write(prompt);
    if (!await _input.moveNext()) return null;
    return _input.current;
  }

  @override
  void writeLine(String text) => stdout.writeln(text);

  Future<void> close() => _input.cancel();
}
