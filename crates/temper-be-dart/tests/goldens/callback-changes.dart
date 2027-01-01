// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

String show(List<int> ls) => temper.listJoin(ls, ',', (int n) => '$n');

late final List<int> _f;

List<int> get f {
  $init();
  return _f;
}

late int _peeks;

int get peeks {
  $init();
  return _peeks;
}

set peeks(int value) {
  $init();
  _peeks = value;
}

List<String> words(int n) {
  final w = <String>[];
  var i = 0;
  while (i < n) {
    w.add('w$i');
    i = (i + 1).toSigned(32);
  }
  return w;
}

String showWords(List<String> ls) => temper.listJoin(ls, ',', (String s) => s);

late final List<int> _g;

List<int> get g {
  $init();
  return _g;
}

late final List<String> _w;

List<String> get w {
  $init();
  return _w;
}

late final List<String> _v;

List<String> get v {
  $init();
  return _v;
}

late final List<int> _h;

List<int> get h {
  $init();
  return _h;
}

late final List<int> _j;

List<int> get j {
  $init();
  return _j;
}

late final List<int> _k;

List<int> get k {
  $init();
  return _k;
}

late final List<int> _r;

List<int> get r {
  $init();
  return _r;
}

late final List<String> _x;

List<String> get x {
  $init();
  return _x;
}

late final List<String> _y;

List<String> get y {
  $init();
  return _y;
}

late final List<String> _z;

List<String> get z {
  $init();
  return _z;
}

late final List<String> _jw;

List<String> get jw {
  $init();
  return _jw;
}

late final List<int> _nest;

List<int> get nest {
  $init();
  return _nest;
}

int total<L extends List<int>>(L ls) =>
    temper.listReduceFrom(ls, 0, (int sum, int n) => (sum + n).toSigned(32));

int totalValues<M extends Map<String, int>>(M m) {
  return temper.listReduceFrom(
    temper.mapToList(m),
    0,
    (int sum, MapEntry<String, int> e) => (sum + e.value).toSigned(32),
  );
}

temper.Generator<T> generated<T>(temper.Generator<T> Function() make) => make();

temper.Generator<String> fresh() {
  return generated<String>(
    () => temper.Generator<String>(() sync* {
      var i = 0;
      while (i < 1) {
        yield showWords(words(1));
        i = (i + 1).toSigned(32);
      }
    }),
  );
}

String stepped(temper.Generator<String> g) {
  final got = <String>[];
  final temper.GeneratorResult<String> r = g.next();
  if (r is temper.ValueResult<String>) {
    got.add(r.value);
  }
  if (got.isEmpty) {
    return 'done';
  } else {
    return temper.listGet(got, 0);
  }
}

late temper.Generator<String> _current;

temper.Generator<String> get current {
  $init();
  return _current;
}

set current(temper.Generator<String> value) {
  $init();
  _current = value;
}

late final List<int> _t;

List<int> get t {
  $init();
  return _t;
}

late final List<int> _u;

List<int> get u {
  $init();
  return _u;
}

late final List<int> _s;

List<int> get s {
  $init();
  return _s;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<int> b = List<int>.of(const <int>[1, 2]);
  temper.listAddAll(b, b);
  final List<int> c = List<int>.of(const <int>[1, 2]);
  temper.listAddAll(c, c, 1);
  final List<int> d = List<int>.of(const <int>[1, 2, 3]);
  final List<int> removed = temper.listSplice(d, 1, 1, d);
  print('self ${show(b)} ${show(c)} ${show(d)} ${show(removed)}');
  final List<int> e = List<int>.of(const <int>[1, 2]);
  final List<int> kept = temper.listFilter(e, (int n) => n > 0);
  e.add(3);
  print('filter ${show(kept)} ${show(e)}');
  _f = List<int>.of(const <int>[3, 1, 2]);
  _peeks = 0;
  temper.listSort(_f, (int a, int z) {
    _peeks = (_peeks + _f.length).toSigned(32);
    return (a - z).toSigned(32);
  });
  print('peeking ${show(_f)}');
  _g = List<int>.of(const <int>[1, 2]);
  final int grown = temper.listReduceFrom(_g, 0, (int sum, int n) {
    if (_g.length < 4) {
      _g.add(9);
    }
    return (temper.int32Mul(sum, 10) + n).toSigned(32);
  });
  print('reduceFrom growing $grown');
  _w = words(3);
  final List<String> shrunk = temper.listMap(_w, (String s) {
    if (_w.length > 1) {
      temper.listRemoveLast(_w);
    }
    return s;
  });
  print('map shrinking ${showWords(shrunk)}');
  _v = words(3);
  final String all = temper.listReduce(_v, (String acc, String s) {
    if (_v.length > 1) {
      temper.listRemoveLast(_v);
    }
    return '$acc$s';
  });
  print('reduce shrinking $all');
  _h = List<int>.of(const <int>[1, 2]);
  final List<int> filtered = temper.listFilter(_h, (int n) {
    if (_h.length < 4) {
      _h.add(9);
    }
    return true;
  });
  print('filter growing ${show(filtered)}');
  _j = List<int>.of(const <int>[1, 2]);
  final String joined = temper.listJoin(_j, ',', (int n) {
    if (_j.length < 4) {
      _j.add(9);
    }
    return '$n';
  });
  print('join growing $joined');
  _k = List<int>.of(const <int>[1, 2, 3]);
  final List<int> seen = temper.listMap(_k, (int n) {
    if (n == 1) {
      temper.listSet(_k, 1, 7);
    }
    return n;
  });
  print('map setting ${show(seen)}');
  _r = List<int>.of(const <int>[1, 2, 3, 4]);
  final int fromIndex = temper.listReduceFromIndex(_r, 0, 1, (int sum, int n) {
    temper.listRemoveLast(_r);
    return (temper.int32Mul(sum, 10) + n).toSigned(32);
  });
  print('reduceFromIndex shrinking $fromIndex');
  _x = words(4);
  final List<String> skipping = temper.listMap(_x, (String s) {
    if (s == 'w1') {
      temper.listSplice(_x, 0, 1);
    }
    return s;
  });
  print('map removing before ${showWords(skipping)} ${showWords(_x)}');
  _y = words(3);
  final List<String> cleared = temper.listMap(_y, (String s) {
    _y.clear();
    return s;
  });
  print('map clearing ${showWords(cleared)} ${_y.length}');
  _z = words(3);
  final List<String> fewer = temper.listFilter(_z, (String s) {
    if (_z.length > 1) {
      temper.listRemoveLast(_z);
    }
    return true;
  });
  print('filter shrinking ${showWords(fewer)}');
  _jw = words(2);
  final String joinedWords = temper.listJoin(_jw, ',', (String s) {
    if (_jw.length < 4) {
      _jw.add('x${_jw.length}');
    }
    return s;
  });
  print('join growing words $joinedWords');
  _nest = List<int>.of(const <int>[1, 2]);
  final List<String> outer = temper.listMap(
    _nest,
    (int n) => temper.listJoin(_nest, '', (int m) {
      if (_nest.length < 5) {
        _nest.add(temper.int32Mul(m, 10));
      }
      return '$m';
    }),
  );
  print('nested ${showWords(outer)} ${show(_nest)}');
  final Map<String, int> counts = temper.mapOf<String, int>(
    temper.listOf(
      <MapEntry<String, int>>[
        MapEntry<String, int>('a', 1),
        MapEntry<String, int>('b', 2),
      ],
    ),
  );
  print(
    'type parameters ${total<List<int>>(const <int>[1, 2, 3])} ${totalValues(counts)}',
  );
  _current = fresh();
  _current = generated<String>(
    () => temper.Generator<String>(() sync* {
      var i = 0;
      while (i < 2) {
        if (i == 1) {
          _current = fresh();
        } else {
          yield 'first';
        }
        i = (i + 1).toSigned(32);
      }
    }),
  );
  final String firstStep = stepped(_current);
  final String lastStep = stepped(_current);
  print('generator reassigning $firstStep $lastStep ${stepped(_current)}');
  _t = List<int>.of(const <int>[3, 1, 2]);
  temper.listSort(_t, (int a, int z) {
    temper.listSet(_t, 0, 99);
    return (a - z).toSigned(32);
  });
  _u = List<int>.of(const <int>[3, 1, 2]);
  temper.listSort(_u, (int a, int z) {
    final int last = temper.listRemoveLast(_u);
    _u.add((last + 10).toSigned(32));
    return (a - z).toSigned(32);
  });
  print('same length ${show(_t)} ${show(_u)}');
  _s = List<int>.of(const <int>[3, 1, 2]);
  temper.listSort(_s, (int a, int z) {
    if (_s.length < 40) {
      _s.add(0);
    }
    return (a - z).toSigned(32);
  });
  print('sorted ${_s.length}');
}
