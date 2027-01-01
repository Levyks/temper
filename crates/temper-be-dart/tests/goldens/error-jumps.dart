// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class ErrorJumpsException extends temper.TemperException {}

final class NotFound extends ErrorJumpsException {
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

String scan(List<String> keys) {
  $init();
  var out = '';
  final int length = keys.length;
  var i = 0;
  while (i < length) {
    final String k = temper.listGet(keys, i);
    i = (i + 1).toSigned(32);
    try {
      if (k == 'stop') {
        break;
      }
      out = '$out${lookup(k)}';
    } on NotFound catch (e) {
      out = '$out!${e.key}';
    }
  }
  return out;
}

int found(String k) {
  try {
    if (lookup(k) == 1) {
      return 10;
    }
  } on NotFound {
    print('no $k');
  }
  return 0;
}

String noisy(String k) {
  print('made $k');
  return k;
}

String skim(List<String> keys) {
  var out = '';
  var i = 0;
  while (i < keys.length) {
    final String k = temper.listGet(keys, i);
    try {
      if (k == 'z') {
        throw NotFound(noisy(k));
      }
      if (k == 'stop') {
        break;
      }
      try {
        if (k == 'y') {
          throw NotFound(noisy(k));
        }
        if (k == 'skip') {
          i = (i + 1).toSigned(32);
          continue;
        }
      } on NotFound {
        out = '$out!';
      }
      out = '$out$k';
    } on NotFound {
      print('fallback');
    }
    i = (i + 1).toSigned(32);
  }
  return out;
}

final class TooBig extends ErrorJumpsException {
  final int n;

  TooBig(this.n);

  @override
  String get message => 'too big (n: $n)';
}

/// Throws a [TooBig].
int checked(int n) {
  if (n > 2) {
    throw TooBig(n);
  }
  return n;
}

temper.Generator<int> generated(temper.Generator<int> Function() make) =>
    make();

Future<int> resolved(int n) {
  final b = temper.PromiseBuilder<int>();
  b.complete(n);
  return b.promise;
}

Future<int> broken() {
  final b = temper.PromiseBuilder<int>();
  b.breakPromise();
  return b.promise;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(scan(const <String>['a', 'x', 'stop', 'a']));
  print('${found('x')} ${found('a')}');
  print(skim(const <String>['a', 'z', 'y', 'skip', 'b', 'stop', 'c']));
  final temper.Generator<int> caught = generated(
    () => temper.Generator<int>(() sync* {
      var i = 1;
      while (i < 5) {
        try {
          yield temper.int32Mul(i, 10);
          yield checked(i);
        } on TooBig catch (e) {
          yield (-e.n).toSigned(32);
        }
        i = (i + 1).toSigned(32);
      }
    }),
  );
  final taken = <String>[];
  while (true) {
    temper.GeneratorResult<int> r;
    var failed = false;
    temper.GeneratorResult<int>? held = null;
    try {
      held = caught.next();
    } on temper.BrokenGenerator {
      failed = true;
    }
    if (failed) {
      break;
    } else {
      r = held!;
    }
    if (r is temper.ValueResult<int>) {
      taken.add('${r.value}');
    } else {
      break;
    }
  }
  print(temper.listJoin(taken, ' ', (String s) => s));
  final temper.Generator<int> nested = generated(
    () => temper.Generator<int>(() sync* {
      try {
        try {
          yield 1;
          try {
            yield checked(5);
          } on TooBig catch (e) {
            yield (-e.n).toSigned(32);
            yield checked((e.n + 1).toSigned(32));
          }
          yield 99;
        } on TooBig catch (e2) {
          yield temper.int32Mul(e2.n, 100);
        }
        yield checked(7);
      } on TooBig catch (caught) {
        throw temper.withCause(temper.BrokenGenerator(), caught);
      }
    }),
  );
  final got = <String>[];
  while (true) {
    temper.GeneratorResult<int> r2;
    var failed2 = false;
    temper.BrokenGenerator? caught2 = null;
    temper.GeneratorResult<int>? held2 = null;
    try {
      held2 = nested.next();
    } on temper.BrokenGenerator catch (failure) {
      caught2 = failure;
      failed2 = true;
    }
    if (failed2) {
      final temper.BrokenGenerator e = caught2!;
      String? subject;
      final Exception? subject2 = temper.errorCause(e);
      subject = subject2 == null ? null : temper.errorMessage(subject2);
      got.add('broken by ${subject == null ? 'nothing' : subject}');
      break;
    } else {
      r2 = held2!;
    }
    if (r2 is temper.ValueResult<int>) {
      got.add('${r2.value}');
    } else {
      break;
    }
  }
  print(temper.listJoin(got, ' ', (String s) => s));
  final temper.Generator<int> leaving = generated(
    () => temper.Generator<int>(() sync* {
      {
        var i = 1;
        while (i < 9) {
          int v;
          TooBig? caught = null;
          int? held = null;
          try {
            held = checked(i);
          } on TooBig catch (failure) {
            caught = failure;
          }
          if (held == null) {
            final TooBig e = caught!;
            yield (-e.n).toSigned(32);
            if (e.n == 3) {
              i = (i + 1).toSigned(32);
              continue;
            }
            break;
          } else {
            v = held;
          }
          yield v;
          i = (i + 1).toSigned(32);
        }
      }
      yield 100;
    }),
  );
  final left = <String>[];
  while (true) {
    temper.GeneratorResult<int> r3;
    var failed3 = false;
    temper.GeneratorResult<int>? held3 = null;
    try {
      held3 = leaving.next();
    } on temper.BrokenGenerator {
      failed3 = true;
    }
    if (failed3) {
      break;
    } else {
      r3 = held3!;
    }
    if (r3 is temper.ValueResult<int>) {
      left.add('${r3.value}');
    } else {
      break;
    }
  }
  print(temper.listJoin(left, ' ', (String s) => s));
  temper.launch(() async {
    int a;
    try {
      int t1;
      try {
        t1 = await temper.settled(resolved(3));
      } on temper.BrokenPromise {
        t1 = 0;
      }
      a = checked(t1);
    } on TooBig catch (e) {
      int t2;
      try {
        t2 = await temper.settled(resolved(100));
      } on temper.BrokenPromise {
        t2 = 0;
      }
      a = (t2 + e.n).toSigned(32);
    }
    int b;
    try {
      int inner;
      try {
        inner = await temper.settled(broken());
      } on temper.BrokenPromise {
        try {
          inner = await temper.settled(resolved(7));
        } on temper.BrokenPromise {
          inner = 0;
        }
      }
      int t3;
      try {
        t3 = await temper.settled(resolved(1));
      } on temper.BrokenPromise {
        t3 = 0;
      }
      b = checked((inner + t3).toSigned(32));
    } on TooBig catch (e2) {
      b = (-e2.n).toSigned(32);
    }
    int d;
    try {
      final int x = await temper.settled(resolved(1));
      d = (x + await temper.settled<int>(broken())).toSigned(32);
    } on temper.BrokenPromise {
      d = -1;
    }
    var c = '';
    {
      var i = 1;
      while (i < 5) {
        try {
          int got;
          try {
            got = await temper.settled(resolved(i));
          } on temper.BrokenPromise {
            got = 0;
          }
          if (got == 2) {
            i = (i + 1).toSigned(32);
            continue;
          }
          if (got == 4) {
            break;
          }
          c = '$c ${checked(got)}';
        } on TooBig catch (e3) {
          int n;
          try {
            n = await temper.settled(resolved((-e3.n).toSigned(32)));
          } on temper.BrokenPromise {
            n = 0;
          }
          c = '$c $n';
        }
        i = (i + 1).toSigned(32);
      }
    }
    print('$a $b $d$c');
    var left = '';
    {
      var i = 1;
      while (i < 9) {
        int v;
        TooBig? caught = null;
        int? held = null;
        try {
          int t4;
          try {
            t4 = await temper.settled(resolved(i));
          } on temper.BrokenPromise {
            t4 = 0;
          }
          held = checked(t4);
        } on TooBig catch (failure) {
          caught = failure;
        }
        if (held == null) {
          final TooBig big = caught!;
          int m;
          try {
            m = await temper.settled(resolved(big.n));
          } on temper.BrokenPromise {
            m = 0;
          }
          left = '$left !$m';
          if (m == 3) {
            i = (i + 1).toSigned(32);
            continue;
          }
          break;
        } else {
          v = held;
        }
        left = '$left $v';
        i = (i + 1).toSigned(32);
      }
    }
    print('left$left');
  });
}
