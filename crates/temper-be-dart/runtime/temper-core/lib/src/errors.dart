/// The class of every error that Temper code declares, core's own and
/// each library's, whose root extends it.
///
/// It's an [Exception], as what a caller may handle, where a [Panic] is
/// an [Error], which no Temper handler catches.
abstract class TemperException implements Exception {
  Object? _cause;

  /// What this error says, as `not found (key: y)`.
  String get message;

  /// The error being handled where this one was thrown, if any.
  Object? get cause => _cause;

  @override
  String toString() {
    final name = '$runtimeType';
    return message.isEmpty ? name : '$name: $message';
  }
}

/// [error], with [cause] as its cause, as Temper's `throw` in a handler
/// gives the error that it makes there.
E withCause<E extends TemperException>(E error, Object cause) {
  error._cause = cause;
  return error;
}

/// What any exception says: a Temper error's message, a host's where it
/// has one, or else its text.
String errorMessage(Exception error) => switch (error) {
      TemperException(:final message) => message,
      FormatException(:final message) => message,
      _ => error.toString(),
    };

/// What caused an exception, where that's an exception too.
Exception? errorCause(Exception error) {
  final cause = error is TemperException ? error.cause : null;
  return cause is Exception ? cause : null;
}

/// The root of core's own declared errors.
sealed class CoreException extends TemperException {}

/// What a map's `get` throws for a key it doesn't have. Its message
/// doesn't repeat the key, which may be large or secret.
final class MissingKey extends CoreException {
  @override
  String get message => 'missing key';
}

/// What a conversion throws for a value it can't convert. Its message
/// says what was wanted, as `invalid Int32`, without repeating the input.
final class ParseException extends CoreException {
  ParseException(this.message);

  @override
  final String message;
}

/// What making a string from a code point throws for one that isn't a
/// Unicode scalar value.
final class InvalidCodePoint extends CoreException {
  @override
  String get message => 'invalid code point';
}

/// What making a string from bytes throws for bytes that aren't valid
/// UTF-8.
final class InvalidUtf8 extends CoreException {
  @override
  String get message => 'invalid utf8';
}

/// What awaiting a broken promise throws, caused by what broke it.
final class BrokenPromise extends CoreException {
  @override
  String get message => 'broken promise';
}

/// What a generator's `next()` throws when its body throws an error that
/// it declares, which is its cause; the generator is done after.
final class BrokenGenerator extends CoreException {
  @override
  String get message => 'broken generator';
}

/// A Temper panic: an [Error], so no handler of generated code catches
/// it, and a test framework reports it as the test's failure.
final class Panic extends Error {
  Panic(this.message, [this.cause]);

  final String message;

  /// The error that an `orelse panic()` was handling, if any.
  final Object? cause;

  @override
  String toString() => 'Panic: $message';
}

/// Panics, as Temper's `panic()` does.
Never panic([String message = 'panic', Object? cause]) =>
    throw Panic(message, cause);

/// Panics for an index out of bounds of a list or string, as core's docs
/// say reading or writing there does.
Never indexOutOfBounds(int index, int length) =>
    panic('index $index out of bounds for length $length');

/// A test's failure, which ends the test: an [Error], so no handler of
/// generated code catches it.
final class TestFailed extends Error {
  TestFailed(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Whether [block] panicked, for std's `Test.assertPanics`: whether it
/// threw anything but a test's failure, Temper's or `package:test`'s,
/// which passes through. The block can't throw a declared error, so a
/// host's own exception counts as a panic.
bool blockPanics(void Function() block) {
  try {
    block();
  } catch (e) {
    if (e is TestFailed || '${e.runtimeType}' == 'TestFailure') rethrow;
    return true;
  }
  return false;
}

/// [value] as a [T], which panics where it isn't one, as Temper's `as`
/// does.
T cast<T>(Object? value) => value is T ? value : panic('failed cast');
