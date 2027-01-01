// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class ErrorCausesException extends temper.TemperException {}

final class NotFound extends ErrorCausesException {
  final String key;

  NotFound(this.key);

  @override
  String get message => 'not found (key: $key)';
}

/// Throws a [NotFound].
int lookup(String key) {
  $init();
  if (key == 'a') {
    return 1;
  }
  throw NotFound(key);
}

final class Wrapped extends ErrorCausesException {
  final String label;
  final Wrapped? first;

  Wrapped(this.label, this.first);

  @override
  String get message =>
      'wrapped (label: $label, first: ${first == null ? 'null' : 'Wrapped'})';
}

/// Throws a [Wrapped].
int wrapLookup(String name) {
  $init();
  try {
    return lookup(name);
  } on NotFound catch (failure) {
    throw temper.withCause(Wrapped('outer', Wrapped('inner', null)), failure);
  }
}

final class Retry extends ErrorCausesException {
  final String reason;
  final int tries;

  Retry(String cause, [int? tries])
      : reason = 'retry $cause',
        tries = tries ?? 1;

  @override
  String get message => 'retry (reason: $reason, tries: $tries)';
}

/// Throws a [Retry].
int retried(String name, int n) {
  $init();
  try {
    return lookup(name);
  } on NotFound catch (failure) {
    if (n > 1) {
      throw temper.withCause(Retry(name, n), failure);
    }
    throw temper.withCause(Retry(name), failure);
  }
}

String firstCause(String name) {
  try {
    return '${wrapLookup(name)}';
  } on Wrapped catch (e) {
    final Wrapped? first = e.first;
    final String inner =
        first != null && temper.errorCause(first) == null ? 'none' : 'some';
    final value = '${e.label} ';
    String? subject1;
    final Exception? subject2 = temper.errorCause(e);
    subject1 = subject2 == null ? null : temper.errorMessage(subject2);
    final string1 = '$value${subject1 == null ? 'none' : subject1}, ';
    final String? subject3 = first == null ? null : first.label;
    return '$string1${subject3 == null ? '-' : subject3} $inner';
  }
}

String retryCause(String name, int n) {
  try {
    return '${retried(name, n)}';
  } on Retry catch (e) {
    final string2 = '${e.reason} ${e.tries} ';
    String? subject4;
    final Exception? subject2 = temper.errorCause(e);
    subject4 = subject2 == null ? null : temper.errorMessage(subject2);
    return '$string2${subject4 == null ? 'none' : subject4}';
  }
}

final class First extends ErrorCausesException {
  final int n;

  First(this.n);

  @override
  String get message => 'first (n: $n)';
}

final class Second extends ErrorCausesException {
  @override
  String get message => 'second';
}

/// Throws a [First].
int first(int n) {
  throw First(n);
}

/// Throws a [Second].
int second() {
  throw Second();
}

/// Throws a [First].
int again() {
  try {
    return first(1);
  } on First {
    rethrow;
  }
}

/// Throws a [ErrorCausesException].
int wrapped() {
  try {
    return first(2);
  } on First catch (e) {
    throw temper.withCause(Second(), e);
  }
}

/// Throws a [Second].
int called() {
  try {
    return first(3);
  } on First {
    return second();
  }
}

/// Throws a [ErrorCausesException].
int twice() {
  try {
    return wrapped();
  } on ErrorCausesException {
    rethrow;
  }
}

/// Throws a [ErrorCausesException].
int rewrapped() {
  try {
    return wrapped();
  } on ErrorCausesException catch (e) {
    throw temper.withCause(First(4), e);
  }
}

late First _kept;

First get kept {
  $init();
  return _kept;
}

set kept(First value) {
  $init();
  _kept = value;
}

/// Throws a [First].
int thrownBefore() {
  try {
    return first(6);
  } on First {
    throw kept;
  }
}

final First fresh = First(7);

/// Throws a [First].
int madeBefore(int n) {
  try {
    return first(n);
  } on First {
    throw fresh;
  }
}

String chain(Exception e) {
  final Exception? c = temper.errorCause(e);
  if (c == null) {
    return temper.errorMessage(e);
  } else {
    return '${temper.errorMessage(e)} <- ${chain(c)}';
  }
}

int report(String name, Exception e) {
  print('$name: ${chain(e)}');
  return 0;
}

/// Throws a [ErrorCausesException].
int looped(List<int> ns) {
  try {
    return first(10);
  } on First catch (e) {
    final int length = ns.length;
    var i = 0;
    while (i < length) {
      final int n = temper.listGet(ns, i);
      i = (i + 1).toSigned(32);
      if (n > 12) {
        throw temper.withCause(First(n), e);
      }
    }
    return 0;
  }
}

/// Throws a [ErrorCausesException].
int nested() {
  try {
    return first(11);
  } on First {
    try {
      return second();
    } on Second catch (f) {
      throw temper.withCause(First(12), f);
    }
  }
}

/// Throws a [ErrorCausesException].
int after() {
  try {
    return first(13);
  } on First catch (e) {
    try {
      second();
    } on Second {
    }
    throw temper.withCause(Second(), e);
  }
}

/// Throws a [Second].
int calling(int Function() f) => f();

/// Throws a [ErrorCausesException].
int literal() {
  try {
    return first(14);
  } on First {
    return calling(() {
      throw Second();
    });
  }
}

temper.Generator<int> made(temper.Generator<int> Function() make) => make();

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(firstCause('x'));
  print('${retryCause('y', 1)}; ${retryCause('z', 3)}');
  _kept = First(0);
  try {
    first(5);
  } on First catch (e) {
    _kept = e;
  }
  try {
    again();
  } on First catch (e2) {
    report('again', e2);
  }
  try {
    wrapped();
  } on ErrorCausesException catch (e3) {
    report('wrapped', e3);
  }
  try {
    called();
  } on Second catch (e4) {
    report('called', e4);
  }
  try {
    twice();
  } on ErrorCausesException catch (e5) {
    report('twice', e5);
  }
  try {
    rewrapped();
  } on ErrorCausesException catch (e6) {
    report('rewrapped', e6);
  }
  try {
    thrownBefore();
  } on First catch (e7) {
    report('thrown before', e7);
  }
  try {
    madeBefore(8);
  } on First catch (e8) {
    report('made before', e8);
  }
  try {
    madeBefore(9);
  } on First catch (e9) {
    report('made before', e9);
  }
  try {
    looped(const <int>[15]);
  } on ErrorCausesException catch (e10) {
    report('looped', e10);
  }
  try {
    nested();
  } on ErrorCausesException catch (e11) {
    report('nested', e11);
  }
  try {
    after();
  } on ErrorCausesException catch (e12) {
    report('after', e12);
  }
  try {
    literal();
  } on ErrorCausesException catch (e13) {
    report('literal', e13);
  }
  final temper.Generator<int> g = made(
    () => temper.Generator<int>(() sync* {
      try {
        try {
          first(17);
        } on First catch (e) {
          yield 1;
          throw temper.withCause(Second(), e);
        }
      } on Second catch (e2) {
        report('yielded', e2);
      }
    }),
  );
  g.next();
  g.next();
}
