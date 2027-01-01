// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

abstract mixin class Shape {
  int get area;

  String describe() => 'shape of area $area';
}

final class Rect with Shape {
  final int w;
  final int h;

  const Rect(this.w, this.h);

  static const Rect unit = Rect(1, 1);

  @override
  int get area => temper.int32Mul(w, h);

  @override
  String toString() => 'Rect($w, $h)';

  Rect scaled(int k) => Rect(temper.int32Mul(w, k), temper.int32Mul(h, k));
}

final class Square with Shape {
  final int _side;

  const Square(int side) : _side = side;

  @override
  int get area => temper.int32Mul(_side, _side);

  @override
  String describe() => 'square of side $_side';
}

final class Counter {
  int count;
  int _hidden;

  Counter()
      : count = 0,
        _hidden = 0;

  int get doubled => temper.int32Mul(count, 2);

  set doubled(int value) {
    count = (value - count).toSigned(32);
  }

  set added(int value) {
    count = (count + value).toSigned(32);
  }

  Counter bump() {
    count = (count + 1).toSigned(32);
    _hidden = (_hidden + 1).toSigned(32);
    return this;
  }

  bool same(Counter other) => _hidden == other._hidden;

  static Counter zero() => Counter();
}

final class Point {
  final int x;
  final int y;

  const Point(this.x, this.y);

  bool eq(Point other) {
    if (x == other.x) {
      return y == other.y;
    } else {
      return false;
    }
  }
}

final class Loose {
  final int n;

  const Loose(this.n);

  bool eq(Loose other) {
    if (n == other.n) {
      return true;
    } else {
      return n == (-other.n).toSigned(32);
    }
  }

  bool mirrors(Loose other) {
    if (other.eq(this)) {
      return eq(other);
    } else {
      return false;
    }
  }
}

Loose? maybeLoose(int n) {
  if (n == 0) {
    return null;
  } else {
    return Loose(n);
  }
}

final class Boxed<T> {
  final T value;
  final int tag;

  const Boxed(this.value, this.tag);

  bool eq(Boxed<T> other) => tag == other.tag;

  bool sameAs(Boxed<T> other) {
    if (eq(other)) {
      return other.eq(this);
    } else {
      return false;
    }
  }
}

final class Holder {
  final Loose loose;
  final String tag;

  const Holder(this.loose, this.tag);

  bool eq(Holder other) {
    if (loose.eq(other.loose)) {
      return tag == other.tag;
    } else {
      return false;
    }
  }
}

final class Version {
  final int major;
  final int minor;

  const Version(this.major, this.minor);

  int compareTo(Version other) {
    if (major != other.major) {
      return major.compareTo(other.major);
    } else {
      return minor.compareTo(other.minor);
    }
  }
}

final class Stock {
  late final int count;
  late List<int> _itemsVar;
  late final int size;

  Stock(List<int> items, [int? count]) {
    count ??= items.length;
    this.count = count;
    _itemsVar = items;
    size = items.length;
  }

  List<int> get items => _itemsVar;

  set items(List<int> value) {
    _itemsVar = value;
  }

  int sizeNow() => items.length;
}

Shape shape(Shape x) => x;

final class Theme {
  final String fg;
  final String bg;
  final int size;
  final bool bold;
  final String? note;

  const Theme(this.fg, this.bg, this.size, this.bold, [this.note]);

  String weight() {
    if (bold) {
      return 'bold';
    } else {
      return 'plain';
    }
  }

  @override
  String toString() {
    final string1 = '$fg/$bg $size ${weight()}';
    final String? subject1 = note;
    return '$string1${subject1 == null ? '' : subject1}';
  }
}

Theme picked(Theme t, String why) {
  print(why);
  return t;
}

String noted(String s) {
  print(s);
  return s;
}

final class Tally {
  int count;
  final String name;

  Tally(this.count, this.name);
}

String renamed(Tally t, String name) {
  t.count = (t.count + 10).toSigned(32);
  return name;
}

typedef LooseEq = bool Function(Loose? a, Loose? b);

String compared(LooseEq eq) {
  final List<int> ns = const <int>[0, 1, -1, 2];
  final out = <String>[];
  final int length = ns.length;
  var i = 0;
  while (i < length) {
    final int a = temper.listGet(ns, i);
    i = (i + 1).toSigned(32);
    final int length2 = ns.length;
    var i2 = 0;
    while (i2 < length2) {
      final int b = temper.listGet(ns, i2);
      i2 = (i2 + 1).toSigned(32);
      out.add(eq(maybeLoose(a), maybeLoose(b)) ? 'T' : 'f');
    }
  }
  return temper.listJoin(out, '', (String s) => s);
}

Type typeNamed(int n) {
  if (n == 0) {
    return temper.typeOf<void>();
  } else if (n == 1) {
    return temper.typeOf<bool>();
  } else if (n == 2) {
    return temper.typeOf<int>();
  } else if (n == 3) {
    return temper.typeOf<int>();
  } else if (n == 4) {
    return temper.typeOf<double>();
  } else {
    return temper.typeOf<String>();
  }
}

Type same(Type t) => t;

final class Sql {
  final List<String> _parts;

  Sql() : _parts = <String>[];

  void appendSafe(String s) {
    _parts.add(s);
  }

  void appendString(String? x) {
    _parts.add(x == null ? 'NULL' : '\'$x\'');
  }

  void appendInt(int x) {
    _parts.add('$x');
  }

  void appendShape(Shape x) {
    _parts.add('shape ${x.area}');
  }

  void appendRect(Rect x) {
    _parts.add('rect ${x.toString()}');
  }

  String get accumulated => temper.listJoin(_parts, '', (String p) => p);
}

abstract mixin class Limited {
  int next(int n);

  int tooFar();
}

final class Stepper implements Limited {
  final int limit;

  const Stepper(this.limit);

  @override
  int next(int n) {
    if (n < limit) {
      return (n + 1).toSigned(32);
    } else {
      return tooFar();
    }
  }

  @override
  int tooFar() {
    temper.panic();
  }
}

abstract mixin class Failing<T> {
  T fail();
}

final class IntFailing implements Failing<int> {
  @override
  int fail() {
    temper.panic();
  }
}

final class AnyFailing<T> implements Failing<T> {
  @override
  T fail() {
    temper.panic();
  }
}

T orFail<T>(bool ok, T x, Failing<T> f) {
  if (ok) {
    return x;
  } else {
    return f.fail();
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
  final r = Rect(2, 3);
  print(r.toString());
  print('${r.area}');
  final Shape s = shape(r);
  print(s.describe());
  final Shape q = shape(Square(4));
  print(q.describe());
  print('${q.area}');
  print('${r.scaled(2).scaled(3).area}');
  print(Rect.unit.scaled(5).toString());
  final Counter c = Counter.zero();
  c.bump().bump();
  print('${c.count}');
  c.doubled = 10;
  print('${c.doubled}');
  print('${c.same(Counter().bump().bump())}');
  c.added = 5;
  int added;
  int t2;
  final t = 2;
  c.added = t;
  t2 = t;
  c.added = t2;
  added = t2;
  print('$added ${c.count}');
  print('${Point(1, 2).eq(Point(1, 2))} ${!Point(1, 2).eq(Point(2, 1))}');
  print('${Holder(Loose(3), 'a').eq(Holder(Loose(-3), 'a'))}');
  final loose = Loose(2);
  final string2 = '${loose.mirrors(Loose(-2))} ';
  final Loose? left = maybeLoose(-2);
  final value1 = '$string2${left == null ? false : left.eq(loose)} ';
  final Loose left2 = loose;
  final Loose? right = maybeLoose(0);
  final string3 = '$value1${right == null ? false : left2.eq(right)} ';
  final Loose? left3 = maybeLoose(0);
  print('$string3${!(left3 == null ? false : left3.eq(loose))}');
  String matched;
  final Loose? subject = maybeLoose(-2);
  matched = (subject == null ? false : subject.eq(loose)) ? 'loose' : 'other';
  print(matched);
  final b1 = Boxed<String>('x', 1);
  final b3 = Boxed<String>('z', 2);
  print(
    '${b1.value} ${b1.eq(Boxed<String>('y', 1))} ${!b1.eq(b3)} ${b1.sameAs(Boxed<String>('y', 1))} ${b3.sameAs(b1)}',
  );
  print(
    '${Version(1, 2).compareTo(Version(1, 3)) < 0} ${Version(2, 0).compareTo(Version(1, 9)) >= 0}',
  );
  print('${q is Square} ${s is Square}');
  final Square sq = temper.cast<Square>(q);
  print('${sq.area}');
  if (s is Rect) {
    print('${s.w}');
  }
  final st = Stock(const <int>[4, 5]);
  st.items = const <int>[1, 2, 3];
  print('${st.count} ${st.size} ${st.sizeNow()} ${st.items.length}');
  final plain = Theme('black', 'white', 12, false);
  final loud = Theme(plain.fg, plain.bg, 20, true, '!');
  final dark = Theme(plain.bg, plain.fg, loud.size, loud.bold, loud.note);
  print('${plain.toString()} | ${loud.toString()} | ${dark.toString()}');
  Theme mixed;
  final Theme spread = picked(dark, 'old');
  final String arg = spread.bg;
  final String arg2 = noted('red');
  final bool arg3 = spread.bold;
  final String? arg4 = spread.note;
  mixed = Theme(arg2, arg, 9, arg3, arg4);
  print(mixed.toString());
  Theme ordered;
  final Theme spread2 = picked(plain, 'first');
  ordered = Theme(
    noted('second'),
    noted('third'),
    spread2.size,
    spread2.bold,
    spread2.note,
  );
  print(ordered.toString());
  final first = Tally(1, 'a');
  final second = Tally(first.count, renamed(first, 'b'));
  print('${first.count} ${second.count} ${second.name}');
  print(
    compared(
      (Loose? a, Loose? b) => a == null
          ? b == null
          : b == null ? false : a.eq(b),
    ),
  );
  print(
    compared(
      (Loose? a, Loose? b) => !(a == null
          ? b == null
          : b == null ? false : a.eq(b)),
    ),
  );
  print(
    compared(
      (Loose? a, Loose? b) => b == null
          ? a == null
          : a == null ? false : b.eq(a),
    ),
  );
  print(
    compared((Loose? a, Loose? b) {
      if (a == null) {
        return false;
      }
      if (b == null) {
        return false;
      }
      return a.mirrors(b);
    }),
  );
  final Type favorite = same(temper.typeOf<int>());
  var named = 0;
  var i = 0;
  while (i < 6) {
    typeNamed(i);
    named = (named + 1).toSigned(32);
    i = (i + 1).toSigned(32);
  }
  print('$named types');
  final sql = Sql();
  sql.appendString('it');
  sql.appendString(null);
  sql.appendInt(3);
  sql.appendShape(Square(2));
  sql.appendRect(Rect(1, 2));
  print(sql.accumulated);
  final seven = 7;
  final accumulator = Sql();
  accumulator.appendSafe('SELECT ');
  accumulator.appendInt(seven);
  accumulator.appendSafe(', ');
  accumulator.appendString('x');
  accumulator.appendSafe(' FROM ');
  accumulator.appendRect(Rect(2, 2));
  print(accumulator.accumulated);
  final Limited stepper = Stepper(3);
  print('next ${stepper.next(1)}');
  print(
    '${orFail<int>(true, 4, IntFailing())} ${orFail<String>(true, 's', AnyFailing<String>())}',
  );
}
