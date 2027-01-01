import 'dart:io';

/// Writes a line to stderr.
void writeError(String text) => stderr.writeln(text);

/// Ends the program as failed, once what it wrote is out.
Future<void> exitFailed() async {
  await stdout.flush();
  await stderr.flush();
  exit(1);
}

/// Makes the program fail when it ends.
void failAtExit() => exitCode = 1;
