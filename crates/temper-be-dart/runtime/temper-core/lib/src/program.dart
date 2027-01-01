import 'dart:async';

import 'errors.dart';
import 'platform_web.dart' if (dart.library.io) 'platform_io.dart';

/// Runs a library's top level, [init], as a program's `main` does, then
/// the `async` blocks it started.
///
/// An error that [init] throws ends the program, failing. One that
/// escapes an `async` block is reported, the other blocks run on, and the
/// program fails when it ends.
void runProgram(void Function() init) {
  var stopped = false;
  runZoned(
    () {
      try {
        init();
      } catch (error, stack) {
        stopped = true;
        // Not in this zone, where nothing that waits runs any more, as
        // writing may.
        Zone.root.run(() {
          _report(error, stack);
          exitFailed();
        });
      }
    },
    zoneSpecification: ZoneSpecification(
      handleUncaughtError: (_, __, ___, error, stack) {
        if (stopped) return;
        _report(error, stack);
        failAtExit();
      },
      // After a failure, nothing that was waiting runs.
      scheduleMicrotask: (self, parent, zone, run) {
        parent.scheduleMicrotask(zone, () {
          if (!stopped) run();
        });
      },
    ),
  );
}

void _report(Object error, StackTrace stack) {
  final text = StringBuffer('Uncaught $error');
  Object? cause = _causeOf(error);
  // A cause that causes itself, which only a host could make, ends this.
  for (var i = 0; cause != null && i < 32; i++) {
    text.write('\ncaused by $cause');
    cause = _causeOf(cause);
  }
  writeError('$text\n$stack');
}

Object? _causeOf(Object error) => switch (error) {
      TemperException(:final cause) => cause,
      Panic(:final cause) => cause,
      _ => null,
    };
