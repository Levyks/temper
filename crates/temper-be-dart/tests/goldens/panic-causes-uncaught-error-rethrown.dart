// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class Problem extends temper.TemperException {}

final class NotPositive extends Problem {
  final int n;

  NotPositive(this.n);

  @override
  String get message => 'not positive (n: $n)';
}

/// Throws a [NotPositive].
int positive(int n) {
  if (n <= 0) {
    throw NotPositive(n);
  }
  return n;
}

/// Throws a [NotPositive].
int zero() {
  throw NotPositive(0);
}

/// Throws a [NotPositive].
int again(int n) {
  try {
    return positive(n);
  } on NotPositive catch (e, trace1) {
    try {
      return zero();
    } on NotPositive {
      Error.throwWithStackTrace(e, trace1);
    }
  }
}

/// Throws a [NotPositive].
int twice(int n) {
  try {
    return again(n);
  } on NotPositive {
    rethrow;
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
  print('before');
  twice(-1);
  print('after');
}
