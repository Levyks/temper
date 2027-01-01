import 'dart:async';

import 'errors.dart';
import 'generators.dart';
import 'platform_web.dart' if (dart.library.io) 'platform_io.dart';

// Blocks waiting for their first step, and I/O in flight ([trackIo]),
// which [finishAsyncWork] waits for.
int _busy = 0;

// How many [finishAsyncWork] calls are waiting: while any is, a failure
// that escapes a block is kept for them.
int _finishing = 0;
(Object, StackTrace)? _escaped;

/// Starts an `async` block: once the code running now ends, [body] runs
/// until it ends or waits for a promise. Blocks run one at a time, in
/// the order they started or were woken, as everything in an isolate
/// does.
///
/// What [body] throws goes to the zone's uncaught error handler, or
/// while a test ends, to the test.
void launch(Future<void> Function() body) {
  _busy++;
  scheduleMicrotask(() {
    _busy--;
    body().then<void>((_) {}, onError: _escape);
  });
}

void _escape(Object error, StackTrace stack) {
  if (_finishing == 0) {
    Zone.current.handleUncaughtError(error, stack);
  } else {
    _escaped ??= (error, stack);
  }
}

/// [promise], for an `await` of it: each wait for a broken promise
/// throws a [BrokenPromise] of its own, caused by what broke it.
Future<T> settled<T>(Future<T> promise) => promise.then<T>(
      (value) => value,
      onError: (Object error, StackTrace stack) =>
          Error.throwWithStackTrace(withCause(BrokenPromise(), error), stack),
    );

/// A promise, and what settles it. Settling it again does nothing.
final class PromiseBuilder<T> {
  PromiseBuilder() {
    // One that's broken before anything waits for it isn't an uncaught
    // error; each wait still sees it.
    _completer.future.ignore();
  }

  final Completer<T> _completer = Completer<T>();

  Future<T> get promise => _completer.future;

  void complete(T value) {
    if (!_completer.isCompleted) _completer.complete(value);
  }

  void breakPromise() => _break(BrokenPromise());

  /// Breaks the promise for [reason], or for a [BrokenPromise] with a
  /// cause, for that.
  void breakWith(Exception reason) =>
      _break(reason is BrokenPromise ? reason.cause ?? reason : reason);

  void _break(Object reason) {
    if (!_completer.isCompleted) {
      _completer.completeError(reason, StackTrace.current);
    }
  }
}

/// Counts [promise] as I/O in flight until it settles, so that a test
/// waits for it.
Future<T> trackIo<T>(Future<T> promise) {
  _busy++;
  return promise.whenComplete(() => _busy--);
}

/// Waits until no block is ready to run and no I/O is in flight, then
/// throws the first failure that escaped a block meanwhile. Blocks that
/// wait for a promise that nothing settles stay waiting.
Future<void> finishAsyncWork() async {
  _finishing++;
  try {
    do {
      // An event of its own, after every microtask.
      await Future<void>.delayed(
        _busy > 0 ? const Duration(milliseconds: 1) : Duration.zero,
      );
    } while (_busy > 0);
  } finally {
    _finishing--;
  }
  if (_escaped case (final error, final stack)?) {
    _escaped = null;
    Error.throwWithStackTrace(error, stack);
  }
}

/// Runs a test's [body], then, even where it threw, finishes the async
/// work that it started and fails for the failures so far
/// ([softFailToHard]). The body's own failure wins, then the async
/// work's; what else fails is written to stderr.
Future<void> runTest(
  void Function() softFailToHard,
  void Function() body,
) async {
  (Object, StackTrace)? first;
  for (final part in [body, finishAsyncWork, softFailToHard]) {
    try {
      if (part is Future<void> Function()) {
        await part();
      } else {
        part();
      }
    } catch (error, stack) {
      if (first == null) {
        first = (error, stack);
      } else {
        writeError('The test also failed: $error');
      }
    }
  }
  if (first case (final error, final stack)?) {
    Error.throwWithStackTrace(error, stack);
  }
}

// What each promise that a state machine waits for settled as.
final Expando<Object Function()> _outcomes = Expando();

/// Steps [generator] again once [promise] settles, for a generator
/// literal written as a state machine.
void awakeUpon<T, U>(Future<T> promise, Generator<U> generator) {
  void step() {
    try {
      generator.next();
    } catch (error, stack) {
      _escape(error, stack);
    }
  }

  promise.then<void>(
    (value) {
      _outcomes[promise] = () => _Box<T>(value);
      step();
    },
    onError: (Object error, StackTrace stack) {
      _outcomes[promise] = () =>
          Error.throwWithStackTrace(withCause(BrokenPromise(), error), stack);
      step();
    },
  );
}

/// The value of a promise that [awakeUpon] waited for, or the
/// [BrokenPromise] that awaiting it throws.
T promiseResult<T>(Future<T> promise) {
  final outcome = _outcomes[promise] ?? panic('a promise that is not settled');
  return (outcome() as _Box<T>).value;
}

final class _Box<T> {
  const _Box(this.value);

  final T value;
}

/// Starts an `async` block whose body is a generator already made, which
/// runs its first step; [awakeUpon] runs the others.
void launchGenerator<T>(Generator<T> Function() factory) {
  launch(() async => factory().next());
}
