// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

abstract mixin class Port {
  Future<int> ask(int n);
}

sealed class AskException extends temper.TemperException {}

final class Negative extends AskException {
  final int n;

  Negative(this.n);

  @override
  String get message => 'negative (n: $n)';
}

final class Doubler implements Port {
  int calls;

  Doubler() : calls = 0;

  @override
  Future<int> ask(int n) {
    final done = temper.PromiseBuilder<int>();
    temper.launch(() async {
      try {
        int value;
        calls = (calls + 1).toSigned(32);
        if (n < 0) {
          throw Negative(n);
        }
        value = temper.int32Mul(n, 2);
        done.complete(value);
      } on Negative catch (e) {
        done.breakWith(e);
      }
    });
    return done.promise;
  }
}

Future<int> askTwice(Port port, int n) {
  $init();
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      int value;
      final int first = await temper.settled(port.ask(n));
      value = await temper.settled(port.ask(first));
      done.complete(value);
    } on temper.BrokenPromise catch (e) {
      done.breakWith(e);
    }
  });
  return done.promise;
}

Future<String> describe(Port port, int n) {
  final done = temper.PromiseBuilder<String>();
  temper.launch(() async {
    if (n == 0) {
      done.complete('zero');
      return;
    }
    int r;
    try {
      r = await temper.settled(port.ask(n));
    } on temper.BrokenPromise {
      r = -1;
    }
    if (r < 0) {
      done.complete('failed');
      return;
    } else {
      done.complete('got $r');
      return;
    }
  });
  return done.promise;
}

sealed class Source {}

final class Fixed implements Source {
  final int n;

  const Fixed(this.n);
}

final class Asked implements Source {
  final int n;

  const Asked(this.n);
}

Future<int> read(Source source, Port port) {
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      int value;
      if (source is Asked) {
        done.complete(await temper.settled(port.ask(source.n)));
        return;
      } else {
        value = source is Fixed ? source.n : temper.panic();
      }
      done.complete(value);
    } on temper.BrokenPromise catch (e) {
      done.breakWith(e);
    }
  });
  return done.promise;
}

Future<int> total(Port port) {
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      int value;
      var sum = 0;
      var i = 0;
      while (i < 4) {
        if (i == 2) {
          i = (i + 1).toSigned(32);
          continue;
        }
        final int one = await temper.settled(port.ask(i));
        sum = (sum + one).toSigned(32);
        i = (i + 1).toSigned(32);
      }
      value = sum;
      done.complete(value);
    } on temper.BrokenPromise catch (e) {
      done.breakWith(e);
    }
  });
  return done.promise;
}

Future<T> later<T>(T x) {
  final done = temper.PromiseBuilder<T>();
  temper.launch(() async {
    final T value = x;
    done.complete(value);
  });
  return done.promise;
}

Future<int> deep(Port port) {
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      final int value = await temper.settled(askTwice(port, -7));
      done.complete(value);
    } on temper.BrokenPromise catch (e) {
      done.breakWith(e);
    }
  });
  return done.promise;
}

/// Throws a [Negative].
int half(int n) {
  if (n < 0) {
    throw Negative(n);
  }
  return (n ~/ 2).toSigned(32);
}

Future<int> halved(int n) {
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      final int value = half(n);
      done.complete(value);
    } on Negative catch (e) {
      done.breakWith(e);
    }
  });
  return done.promise;
}

Future<int> broken() {
  final done = temper.PromiseBuilder<int>();
  done.breakPromise();
  return done.promise;
}

Future<int> through() {
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      final int value = await temper.settled(broken());
      done.complete(value);
    } on temper.BrokenPromise catch (e) {
      done.breakWith(e);
    }
  });
  return done.promise;
}

String why(temper.BrokenPromise e) {
  final Exception? cause = temper.errorCause(e);
  if (cause != null && cause is Negative) {
    return 'negative ${(cause as Negative).n}';
  } else {
    final String? subject = cause == null ? null : temper.errorMessage(cause);
    if (subject == null) {
      return 'none';
    } else {
      return subject;
    }
  }
}

Future<String> explain(Future<int> p) {
  final done = temper.PromiseBuilder<String>();
  temper.launch(() async {
    String value;
    try {
      value = 'gave ${await temper.settled(p)}';
    } on temper.BrokenPromise catch (e) {
      value = why(e);
    }
    done.complete(value);
  });
  return done.promise;
}

Future<List<int>> search(Port port, int n) {
  final done = temper.PromiseBuilder<List<int>>();
  temper.launch(() async {
    try {
      var i = 1;
      while (i < 3) {
        final int got = await temper.settled(port.ask(i));
        if (got == n) {
          done.complete(temper.listOf(<int>[i]));
          return;
        }
        i = (i + 1).toSigned(32);
      }
      throw Negative((-n).toSigned(32));
    } on Exception catch (e) {
      if (e is! temper.CoreException && e is! AskException) {
        rethrow;
      }
      done.breakWith(e);
    }
  });
  return done.promise;
}

/// Throws a [Negative].
List<int> sure(int n) {
  if (n > 0) {
    return temper.listOf(<int>[n]);
  }
  throw Negative(n);
}

Future<int> found(Port port, int n) {
  final done = temper.PromiseBuilder<int>();
  temper.launch(() async {
    int value;
    try {
      value = (await temper.settled(search(port, n))).length;
    } on temper.BrokenPromise catch (e) {
      final Exception? cause = temper.errorCause(e);
      value = cause != null && cause is Negative ? (cause as Negative).n : 0;
    }
    done.complete(value);
  });
  return done.promise;
}

late final Doubler _doubler;

Doubler get doubler {
  $init();
  return _doubler;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _doubler = Doubler();
  temper.launch(() async {
    int t1;
    try {
      t1 = await temper.settled(askTwice(_doubler, 3));
    } on temper.BrokenPromise {
      t1 = -1;
    }
    print('twice $t1');
    int t2;
    try {
      t2 = await temper.settled(askTwice(_doubler, -3));
    } on temper.BrokenPromise {
      t2 = -1;
    }
    print('fails $t2');
    String t3;
    try {
      t3 = await temper.settled(describe(_doubler, 0));
    } on temper.BrokenPromise {
      t3 = '?';
    }
    print(t3);
    String t4;
    try {
      t4 = await temper.settled(describe(_doubler, 1));
    } on temper.BrokenPromise {
      t4 = '?';
    }
    print(t4);
    String t5;
    try {
      t5 = await temper.settled(describe(_doubler, -1));
    } on temper.BrokenPromise {
      t5 = '?';
    }
    print(t5);
    int t6;
    try {
      t6 = await temper.settled(read(Asked(5), _doubler));
    } on temper.BrokenPromise {
      t6 = -1;
    }
    print('asked $t6');
    int t7;
    try {
      t7 = await temper.settled(read(Fixed(5), _doubler));
    } on temper.BrokenPromise {
      t7 = -1;
    }
    print('fixed $t7');
    int t8;
    try {
      t8 = await temper.settled(total(_doubler));
    } on temper.BrokenPromise {
      t8 = -1;
    }
    print('total $t8');
    String t9;
    try {
      t9 = await temper.settled(later('later'));
    } on temper.BrokenPromise {
      t9 = '?';
    }
    print(t9);
    print('calls ${_doubler.calls}');
    String t10;
    try {
      t10 = await temper.settled(explain(_doubler.ask(4)));
    } on temper.BrokenPromise {
      t10 = '?';
    }
    print(t10);
    String t11;
    try {
      t11 = await temper.settled(explain(deep(_doubler)));
    } on temper.BrokenPromise {
      t11 = '?';
    }
    print(t11);
    String t12;
    try {
      t12 = await temper.settled(explain(halved(-5)));
    } on temper.BrokenPromise {
      t12 = '?';
    }
    print(t12);
    String t13;
    try {
      t13 = await temper.settled(explain(broken()));
    } on temper.BrokenPromise {
      t13 = '?';
    }
    print(t13);
    String t14;
    try {
      t14 = await temper.settled(explain(through()));
    } on temper.BrokenPromise {
      t14 = '?';
    }
    print(t14);
    int t15;
    try {
      t15 = await temper.settled(found(_doubler, 4));
    } on temper.BrokenPromise {
      t15 = 0;
    }
    print('found $t15');
    int t16;
    try {
      t16 = await temper.settled(found(_doubler, 5));
    } on temper.BrokenPromise {
      t16 = 0;
    }
    print('found $t16');
    List<int> t17;
    try {
      t17 = sure(2);
    } on Negative {
      t17 = const <int>[];
    }
    final string = 'sure ${t17.length} ';
    List<int> t18;
    try {
      t18 = sure(-2);
    } on Negative {
      t18 = const <int>[];
    }
    print('$string${t18.length}');
  });
}
