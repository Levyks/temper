// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

abstract mixin class Sized {
  int area();
}

final class Box implements Sized {
  final int w;
  final int h;
  final String? label;

  const Box(this.w, this.h, [this.label]);

  @override
  int area() => temper.int32Mul(w, h);

  @override
  String toString() {
    final String? subject1 = label;
    return '${subject1 == null ? 'box' : subject1} ${w}x$h';
  }
}

final class Two<T> {
  final T first;
  final T second;

  const Two(this.first, this.second);
}

Box grown(Box b) => Box((b.w + 1).toSigned(32), b.h, b.label);

int areaOf(Sized s) => s.area();

final Box a = Box(2, 3);

int said(String s, int n) {
  print(s);
  return n;
}

String both(int x, Box b) => '$x ${b.toString()}';

int widths(Box b, int n) {
  Box t = b;
  {
    var i = 0;
    while (i < n) {
      final Box spread = t;
      t = Box(t.h, (t.w + 1).toSigned(32), spread.label);
      i = (i + 1).toSigned(32);
    }
  }
  while (true) {
    final Box spread1 = t;
    if (Box(spread1.w, 1, spread1.label).area() >= 9) {
      break;
    }
    final Box spread2 = t;
    t = Box((t.w + 1).toSigned(32), spread2.h, spread2.label);
  }
  {
    var i = 0;
    while (i < 2) {
      final Box spread = t;
      final int arg = said('h', t.w);
      final int arg2 = said('w', t.h);
      final String? arg3 = spread.label;
      t = Box(arg2, arg, arg3);
      i = (i + 1).toSigned(32);
    }
  }
  if (t.w > 0) {
    final b2 = Box(b.w, b.h, 'inner');
    print(b2.toString());
  }
  return t.w;
}

final class Step {
  final int n;
  final String tag;

  const Step(this.n, this.tag);

  Step next() => Step((n + 1).toSigned(32), tag);
}

Two<T> swapped<T>(Two<T> t) {
  final Two<T> spread = t;
  return Two<T>(t.second, t.first);
}

sealed class Shape {}

final class Circle implements Shape {
  final int r;

  const Circle(this.r);
}

final class Square implements Shape {
  final int side;

  const Square(this.side);
}

Shape doubled(Shape x) {
  Shape made;
  Shape shape;
  if (x is Circle) {
    final Circle spread = x;
    shape = Circle(temper.int32Mul(x.r, 2));
  } else {
    Square square;
    if (x is Square) {
      final Square spread = x;
      square = Square(temper.int32Mul(x.side, 2));
    } else {
      temper.panic();
    }
    shape = square;
  }
  made = shape;
  return made;
}

int size(Shape x) {
  final int n = x is Circle ? x.r : x is Square ? x.side : temper.panic();
  return n;
}

Box picked(bool c) {
  if (c) {
    return Box(9, a.h, a.label);
  } else {
    return a;
  }
}

Box applied(Box Function(int item) f) => f(4);

final class Dial {
  late int level;
  late final String? note;
  late final int twice;

  Dial([int? level, String? note, int? twice]) {
    level ??= 5;
    note ??= 'n';
    twice ??= temper.int32Mul(level, 2);
    this.level = level;
    this.note = note;
    this.twice = twice;
  }
}

final class Mark {
  final String? note;
  final int size;

  const Mark([String? note, int? size])
      : note = note ?? 'n',
        size = size ?? 2;
}

final class Counted {
  final int n;
  final String tag;

  const Counted(this.n, this.tag);

  static const int zero = 0;
  static const String label = 'c';

  static Counted one() => Counted(1, Counted.label);
}

late Box _u;

Box get u {
  $init();
  return _u;
}

set u(Box value) {
  $init();
  _u = value;
}

int moved() {
  u = Box(7, 7);
  return 0;
}

int checked(Box? maybe, Object any) {
  var n = 0;
  if (maybe != null) {
    final Box spread4 = maybe;
    n = (n + Box(1, spread4.h, spread4.label).h).toSigned(32);
  }
  if (any is Box) {
    final Box spread5 = any;
    n = (n + Box(spread5.w, 2, spread5.label).w).toSigned(32);
  }
  return n;
}

sealed class SizeException extends temper.TemperException {}

final class Negative extends SizeException {
  @override
  String get message => 'negative';
}

/// Throws a [SizeException].
int positive(int n) {
  if (n < 0) {
    throw Negative();
  }
  return n;
}

/// Throws a [SizeException].
Box sized(Box b, int n) => Box(positive(n), b.h, b.label);

int jumped(bool c, Box b) {
  Box x;
  if (c) {
    x = b;
  } else {
    return 0;
  }
  final y = Box(5, x.h, x.label);
  Box z;
  Box spread;
  if (c) {
    spread = b;
  } else {
    return 1;
  }
  z = Box(spread.w, 6, spread.label);
  return (y.area() + z.area()).toSigned(32);
}

int looped(int n) {
  var sum = 0;
  var i = 0;
  while (i < n) {
    Box x;
    if (i < 2) {
      x = a;
    } else {
      break;
    }
    Box y;
    Box spread;
    if (i < 2) {
      spread = a;
    } else {
      break;
    }
    y = Box(spread.w, i, spread.label);
    sum = (sum + (Box(i, x.h, x.label).area() + y.area()).toSigned(32)).toSigned(32);
    i = (i + 1).toSigned(32);
  }
  return sum;
}

int rescued(Box b, int n) {
  Box x;
  Box? held = null;
  try {
    held = sized(b, n);
  } on SizeException {
  }
  if (held == null) {
    return 0;
  } else {
    x = held;
  }
  return Box(x.w, 2, x.label).area();
}

late final temper.PromiseBuilder<int> _gate;

temper.PromiseBuilder<int> get gate {
  $init();
  return _gate;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final Box b = grown(a);
  print('${a.toString()} ${b.toString()} ${areaOf(b)}');
  print(Box(b.w, b.h, 'named').toString());
  final bool wide = a.w > 1 && Box(10, a.h, a.label).area() > 20;
  final p = Two<int>(1, 2);
  final q = Two<int>(p.first, 5);
  print('$wide ${q.first} ${q.second}');
  Box nested;
  final spread = Box(7, a.h, a.label);
  nested = Box(spread.w, 8, spread.label);
  print(both(said('one', 1), Box(a.w, said('two', 2), a.label)));
  print(
    '${nested.toString()} ${a.w > 5 || Box(said('three', 3), a.h, a.label).w == 3}',
  );
  print('${widths(a, 3)}');
  final Step s = Step(1, 's').next().next();
  final same = Two<int>(q.first, q.second);
  final words = Two<String>('a', 'b');
  final Two<String> flipped = swapped(words);
  print(
    '${s.n} ${s.tag} ${same.first}${same.second} ${flipped.first}${flipped.second}',
  );
  print('${size(doubled(Circle(3)))} ${size(doubled(Square(5)))}');
  final Box made = applied((int n) => Box(a.w, n, a.label));
  print(
    '${picked(true).toString()} ${picked(false).toString()} ${made.toString()}',
  );
  final dial = Dial(1, null);
  dial.level = 4;
  final turned = Dial(dial.level, 'm', dial.twice);
  final mark = Mark(null);
  final bigger = Mark(mark.note, 3);
  final value = '${turned.level} ';
  final String? subject3 = turned.note;
  final string = '$value${subject3 == null ? '-' : subject3} ${turned.twice} ';
  final String? subject2 = bigger.note;
  print('$string${subject2 == null ? '-' : subject2} ${bigger.size}');
  Counted counted;
  final Counted spread2 = Counted.one();
  counted = Counted(Counted.zero, spread2.tag);
  print('${counted.n} ${counted.tag} ${Counted.label} ${Counted.one().n}');
  _u = Box(1, 1);
  Box kept;
  final Box spread3 = _u;
  kept = Box(moved(), spread3.h, spread3.label);
  print('${kept.toString()} ${_u.toString()} ${checked(a, b)}');
  int t1;
  try {
    t1 = positive(-1);
  } on SizeException {
    t1 = 0;
  }
  int t2;
  try {
    t2 = positive(5);
  } on SizeException {
    t2 = -1;
  }
  final caught = Box(t1, t2, a.label);
  final string2 = '${caught.toString()} ';
  String t3;
  try {
    t3 = sized(a, 4).toString();
  } on SizeException {
    t3 = '-';
  }
  print('$string2$t3');
  String t4;
  try {
    sized(a, -1);
    t4 = 'sized';
  } on SizeException {
    t4 = 'threw';
  }
  print(t4);
  print('${jumped(true, a)} ${jumped(false, a)} ${looped(5)}');
  print('${rescued(a, 4)} ${rescued(a, -1)}');
  _gate = temper.PromiseBuilder<int>();
  temper.launch(() async {
    Box later;
    final int arg = a.w;
    int arg2;
    try {
      arg2 = await temper.settled(_gate.promise);
    } on temper.BrokenPromise {
      arg2 = -1;
    }
    later = Box(arg, arg2, 'later');
    print(later.toString());
  });
  _gate.complete(6);
}
