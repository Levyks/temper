// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:count_errors/count_errors.dart' as countErrors;
import 'package:temper_core/temper_core.dart' as temper;

import '_connected.dart' as connected;

sealed class HostDeclaredErrorsException extends temper.TemperException {}

final class NotFound extends HostDeclaredErrorsException {
  final String key;

  NotFound(this.key);

  @override
  String get message => 'not found (key: $key)';
}

/// Throws a [NotFound].
int hostLookup(String key) {
  $init();
  return connected.hostLookup(key);
}

int total(String key, String count) {
  try {
    return (hostLookup(key) + countErrors.parseCount(count)).toSigned(32);
  } on Exception catch (e) {
    if (e is! HostDeclaredErrorsException && e is! countErrors.CountException) {
      rethrow;
    }
    print('caught ${temper.errorMessage(e)}');
    return e is NotFound ? -1 : -2;
  }
}

final class Unreadable extends HostDeclaredErrorsException {
  final String key;

  Unreadable(this.key);

  @override
  String get message => 'unreadable (key: $key)';
}

/// Throws a [Unreadable].
int reading(String key, String count) {
  try {
    return (hostLookup(key) + countErrors.parseCount(count)).toSigned(32);
  } on Exception catch (failure) {
    if (failure is! HostDeclaredErrorsException &&
        failure is! countErrors.CountException) {
      rethrow;
    }
    throw temper.withCause(Unreadable(key), failure);
  }
}

sealed class Problem extends temper.TemperException {}

final class Zero extends Problem {
  @override
  String get message => 'zero';
}

/// Throws a [Zero].
int nonzero(int n) {
  if (n == 0) {
    throw Zero();
  } else {
    return n;
  }
}

int ratio(String key, String count) {
  try {
    return temper.int32Div(
      hostLookup(key),
      nonzero(countErrors.parseCount(count)),
    );
  } on Exception catch (e1) {
    if (e1 is! HostDeclaredErrorsException &&
        e1 is! Problem &&
        e1 is! countErrors.CountException) {
      rethrow;
    }
    return -9;
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  countErrors.$init();
  print('before');
  print('${total('a', 'two')} ${total('z', 'two')} ${total('a', 'x')}');
  int r;
  try {
    r = reading('a', 'x');
  } on Unreadable catch (e) {
    final string = '${temper.errorMessage(e)}, caused by ';
    String? subject;
    final Exception? subject2 = temper.errorCause(e);
    subject = subject2 == null ? null : temper.errorMessage(subject2);
    print('$string${subject == null ? 'nothing' : subject}');
    r = 0;
  }
  print(
    '$r ${ratio('a', 'two')} ${ratio('a', 'zero')} ${ratio('a', 'x')} ${ratio('z', 'two')}',
  );
  countErrors.parseCount('x');
  print('after');
}
