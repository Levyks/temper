import 'dart:js_interop';

@JS('console.error')
external void _consoleError(String text);

/// Writes a line to the console, as an error.
void writeError(String text) => _consoleError(text);

/// Does nothing: a page has no exit status.
Future<void> exitFailed() async {}

/// Does nothing: a page has no exit status.
void failAtExit() {}
