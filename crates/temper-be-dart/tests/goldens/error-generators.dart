// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class ErrorGeneratorsException extends temper.TemperException {}

final class TooBig extends ErrorGeneratorsException {
  final int n;

  TooBig(this.n);

  @override
  String get message => 'too big (n: $n)';
}

temper.Generator<T> generated<T>(temper.Generator<T> Function() make) => make();

temper.Generator<T> safely<T>(temper.Generator<T> Function() make) => make();

String why(Exception e) {
  final String mine = e is TooBig ? 'too big ${e.n}' : temper.errorMessage(e);
  final Exception? cause = temper.errorCause(e);
  if (cause == null) {
    return mine;
  } else {
    return '$mine: ${why(cause)}';
  }
}

String take(temper.Generator<int> g, int n) {
  final taken = <String>[];
  while (taken.length < n) {
    temper.GeneratorResult<int> r;
    var failed = false;
    temper.BrokenGenerator? caught = null;
    temper.GeneratorResult<int>? held = null;
    try {
      held = g.next();
    } on temper.BrokenGenerator catch (failure) {
      caught = failure;
      failed = true;
    }
    if (failed) {
      final temper.BrokenGenerator e = caught!;
      return '${temper.listJoin(taken, ' ', (String s) => s)} ${why(e)}';
    } else {
      r = held!;
    }
    if (r is temper.ValueResult<int>) {
      taken.add('${r.value}');
    } else {
      taken.add('done');
      break;
    }
  }
  return temper.listJoin(taken, ' ', (String s2) => s2);
}

temper.Generator<int> upTo(int limit) {
  return generated<int>(
    () => temper.Generator<int>(() sync* {
      try {
        var i = 1;
        while (true) {
          if (i > limit) {
            throw TooBig(i);
          }
          yield i;
          i = (i + 1).toSigned(32);
        }
      } on TooBig catch (caught) {
        throw temper.withCause(temper.BrokenGenerator(), caught);
      }
    }),
  );
}

/// Throws a [TooBig].
int checked(int n, int limit) {
  if (n > limit) {
    throw TooBig(n);
  }
  return n;
}

temper.Generator<int> squares(int limit) {
  return generated<int>(
    () => temper.Generator<int>(() sync* {
      try {
        int t1;
        try {
          t1 = checked(50, limit);
        } on TooBig {
          t1 = 0;
        }
        yield t1;
        var i = 1;
        while (true) {
          yield checked(temper.int32Mul(i, i), limit);
          i = (i + 1).toSigned(32);
        }
      } on TooBig catch (caught) {
        throw temper.withCause(temper.BrokenGenerator(), caught);
      }
    }),
  );
}

temper.Generator<int> count(int n) {
  return safely<int>(
    () => temper.Generator<int>(() sync* {
      var i = 1;
      while (i <= n) {
        yield i;
        i = (i + 1).toSigned(32);
      }
    }),
  );
}

String shown(temper.GeneratorResult<int> r) {
  if (r is temper.ValueResult<int>) {
    return '${r.value}';
  } else {
    return 'done';
  }
}

String firstTwo(temper.Generator<int> g) {
  final String a = shown(g.next());
  String b;
  try {
    b = shown(g.next());
  } on temper.BrokenGenerator {
    b = 'failed';
  }
  return '$a $b';
}

temper.Generator<int> doubled(temper.Generator<int> inner) {
  return generated<int>(
    () => temper.Generator<int>(() sync* {
      try {
        while (true) {
          final temper.GeneratorResult<int> r = inner.next();
          if (r is temper.ValueResult<int>) {
            yield temper.int32Mul(r.value, 2);
          } else {
            break;
          }
        }
      } on temper.BrokenGenerator catch (caught) {
        throw temper.withCause(temper.BrokenGenerator(), caught);
      }
    }),
  );
}

final class Late extends ErrorGeneratorsException {
  @override
  String get message => 'late';
}

/// Throws a [TooBig].
int tooBig(int n) {
  throw TooBig(n);
}

late final temper.PromiseBuilder<int> _ready;

temper.PromiseBuilder<int> get ready {
  $init();
  return _ready;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(take(upTo(3), 9));
  final temper.Generator<int> one = upTo(1);
  print(take(one, 9));
  print(take(one, 9));
  print(take(squares(10), 9));
  print(take(count(2), 9));
  print(
    take(
      generated<int>(
        () => temper.Generator<int>(() sync* {
          yield 5;
        }),
      ),
      9,
    ),
  );
  print(firstTwo(count(1)));
  print(take(doubled(upTo(2)), 9));
  print(take(doubled(count(2)), 9));
  _ready = temper.PromiseBuilder<int>();
  temper.launch(() async {
    try {
      try {
        tooBig(16);
      } on TooBig catch (e) {
        try {
          await temper.settled(_ready.promise);
        } on temper.BrokenPromise {
        }
        throw temper.withCause(Late(), e);
      }
    } on Late catch (e2) {
      print('awaited: ${why(e2)}');
    }
  });
  _ready.complete(1);
}
