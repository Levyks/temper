// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class Grid {
  final int ncols;
  final List<double> values;

  const Grid(this.ncols, this.values);

  double get(int i, int j) =>
      temper.listGet(values, (temper.int32Mul(i, ncols) + j).toSigned(32));

  static Grid? parse(String s) {
    try {
      return parseGrid(s);
    } on temper.ParseException {
      return null;
    }
  }
}

/// Throws a [temper.ParseException].
Grid parseGrid(String s) {
  $init();
  return Grid(1, temper.listOf(<double>[temper.stringToFloat64(s)]));
}

late final Casing _casing_last;

final class Casing {
  final String name;

  const Casing._(this.name);

  bool eq(Casing other) => name == other.name;

  @override
  String toString() => name;

  static const Casing first = Casing._('first');

  static Casing _named(String name) => Casing._(name);

  static Casing get last {
    $init();
    return _casing_last;
  }

  static const String _mark = '#';

  String get marked => '${Casing._mark}$name';
}

sealed class Shape {
  int get size;
}

final class Dot implements Shape {
  @override
  final int size;

  const Dot(this.size);

  Dot? get bigger {
    if (size < 3) {
      return Dot((size + 1).toSigned(32));
    } else {
      return null;
    }
  }

  int? get grown {
    final Dot? subject = bigger;
    if (subject == null) {
      return null;
    } else {
      return subject.scaled(10);
    }
  }

  int scaled(int k) => temper.int32Mul(size, k);
}

final class Line implements Shape {
  @override
  final int size;

  const Line(this.size);
}

final class Carry {
  bool _carrying;

  bool get carrying => _carrying;

  int _state;

  int get state => _state;

  Carry(int start)
      : _carrying = false,
        _state = 0 {
    if (start != 0) {
      _carrying = true;
      _state = start;
    }
  }
}

final class Tagged {
  final String? label;

  const Tagged(this.label);
}

Tagged tagged([String? label]) => Tagged(label);

int weight(int c) {
  final int base = c == 42 ? 0 : 6;
  return (((c > 50 ? 1 : 2) + base).toSigned(32) + c).toSigned(32);
}

String shapeName(Shape s) {
  final String name = s is Dot ? 'dot' : s is Line ? 'line' : temper.panic();
  return name;
}

Shape shapeOf(int n) {
  final Shape shape = n > 1 ? Line(n) : Dot(n);
  return shape;
}

List<int> sizes(Shape s) {
  final List<int> found =
      s is Dot ? temper.listOf(<int>[s.size, s.size]) : const <int>[];
  return found;
}

int rows(List<double> values, int ncols) =>
    temper.int32Div(values.length, ncols);

sealed class Problem extends temper.TemperException {}

final class NoColumns extends Problem {
  @override
  String get message => 'no columns';
}

/// Throws a [NoColumns].
Grid scaled(Grid grid) {
  if (grid.ncols == 0) {
    throw NoColumns();
  }
  return grid;
}

List<double> cubes(Grid grid) {
  try {
    final List<double> more =
        temper.listMap(scaled(grid).values, (double x) => x * x * x);
    return more;
  } on NoColumns catch (failure) {
    temper.panic('panic', failure);
  }
}

void each(List<double> values, void Function(double item) f) {
  var i = 0;
  while (i < values.length) {
    f(temper.listGet(values, i));
    i = (i + 1).toSigned(32);
  }
}

double total(List<double> values) {
  var sum = 0.0;
  each(values, (double x) {
    final double part = x / 2.0;
    sum = sum + part;
  });
  return sum;
}

double half(double x) => x / 2.0;

double cube(double x) => x * 0.25;

double corner(Grid grid) => grid.get(1, 1);

Grid? maybe(int n) {
  if (n > 0) {
    return Grid(n, const <double>[1.0]);
  } else {
    return null;
  }
}

List<double> mapped(Grid grid) {
  Grid t1;
  try {
    t1 = scaled(grid);
  } on NoColumns catch (failure) {
    temper.panic('panic', failure);
  }
  return temper.listMap(t1.values, (double x) {
    if (x.compareTo(1.5) > 0) {
      return x * 2.0;
    } else {
      return x;
    }
  });
}

int byteAt(List<int> digits, bool short, int c) {
  final int byte = short
      ? temper.int32Mul(temper.listGet(digits, c), 17)
      : (temper.int32Mul(temper.listGet(digits, temper.int32Mul(2, c)), 16) +
          temper.listGet<int>(digits, (temper.int32Mul(2, c) + 1).toSigned(32))).toSigned(32);
  return byte;
}

bool ascending(List<int> digits) {
  if (digits.length > 1) {
    return (temper.listGet(digits, 0) + 1).toSigned(32) == temper.listGet(
      digits,
      1,
    );
  } else {
    return false;
  }
}

int firstDrop(List<int> digits) {
  var i = 1;
  while (i < digits.length &&
      temper.listGet(digits, (i - 1).toSigned(32)) <= temper.listGet(digits, i)) {
    i = (i + 1).toSigned(32);
  }
  return i;
}

late int _ticks;

int get ticks {
  $init();
  return _ticks;
}

set ticks(int value) {
  $init();
  _ticks = value;
}

int tick() {
  ticks = (ticks + 1).toSigned(32);
  return ticks;
}

int tickIf(bool short) {
  final int n =
      short ? tick() : (temper.int32Mul(tick(), 10) + tick()).toSigned(32);
  return n;
}

bool ticked() {
  if (ticks > 0) {
    return (temper.int32Mul(tick(), 10) + tick()).toSigned(32) > 0;
  } else {
    return false;
  }
}

int tickWhile() {
  var i = 0;
  while (i < 3 && tick() < tick()) {
    i = (i + 1).toSigned(32);
  }
  return i;
}

final List<int> extras = const <int>[1];

int sizeWith<T>(List<T> items) {
  $init();
  return (items.length + extras.length).toSigned(32);
}

String? text(int n) {
  if (n > 0) {
    return 'x';
  } else {
    return null;
  }
}

int? count(int n) {
  if (n > 0) {
    return n;
  } else {
    return null;
  }
}

Casing? casing(int n) {
  if (n > 0) {
    return Casing.first;
  } else {
    return null;
  }
}

String captured(String s) {
  Grid? found;
  try {
    found = parseGrid(s);
  } on temper.ParseException {
    found = null;
  }
  return temper.listJoin(
    temper.listMap(const <int>[1, 2], (int x) => found == null),
    ',',
    (bool b) => '$b',
  );
}

String bidi() => 'look\u{202E}out';

String word(int n) {
  if (n > 1) {
    return 'b';
  } else {
    return 'a';
  }
}

final class Word {
  final String text;

  const Word(this.text);
}

final class Joiner {
  String out;

  Joiner() : out = '';

  void addWord(Word w) {
    out = '${out}w${w.text}';
  }

  void addFlags(List<bool> x) {
    out = '${out}f${x.length}';
  }

  void addTexts(List<String> x) {
    out = '${out}t${x.length}';
  }

  void addMaybes(List<String?> x) {
    out = '${out}m${x.length}';
  }
}

abstract mixin class Shown {
  @override
  String toString();
}

final class Tag implements Shown {
  final String name;

  const Tag(this.name);

  @override
  String toString() => '<$name>';
}

final class Held<T extends Shown> {
  final T item;
  final Held<T>? next;

  const Held(this.item, this.next);

  @override
  String toString() => 'Held(${item.toString()})';
}

abstract mixin class Effect<T> {}

final class Plain<T> implements Effect<T> {
  final String text;

  const Plain(this.text);
}

final class Happened<T> implements Effect<T> {
  final T event;

  const Happened(this.event);
}

final class Bundle<T> {
  final List<Effect<T>> effects;
  final T first;

  const Bundle(this.effects, this.first);
}

int joinEffects<T>(List<Effect<T>> into, List<Effect<T>> more) {
  final int length = more.length;
  var i = 0;
  while (i < length) {
    final Effect<T> e = temper.listGet(more, i);
    i = (i + 1).toSigned(32);
    into.add(e);
  }
  return into.length;
}

String effectsOf<T>(String text, T event, T other) {
  $init();
  final into = <Effect<T>>[];
  joinEffects<T>(into, temper.listOf(<Effect<T>>[]));
  joinEffects<T>(into, temper.listOf(<Effect<T>>[Plain<T>(text)]));
  joinEffects<T>(
    into,
    temper.listOf(
      <Effect<T>>[Happened<T>(event), Plain<T>('!'), Happened<T>(other)],
    ),
  );
  var shown = '';
  final List<Effect<T>> list = List<Effect<T>>.unmodifiable(into);
  final int length = list.length;
  var i = 0;
  while (i < length) {
    final Effect<T> e = temper.listGet(list, i);
    i = (i + 1).toSigned(32);
    if (e is Plain<T>) {
      shown = '$shown${e.text}';
    } else {
      shown = '$shown*';
    }
  }
  return shown;
}

bool sameHeld<T extends Shown>(Held<T>? a, Held<T>? b) {
  $init();
  final Held<T>? left = a;
  final Held<T>? right = b;
  return left == null
      ? right == null
      : right == null ? false : identical(left, right);
}

abstract mixin class Stepper<T> {
  List<T> step();
}

abstract mixin class Counting<T> implements Stepper<T> {
  int get count;

  set count(int c);

  T made();

  @override
  List<T> step() {
    count = (count + 1).toSigned(32);
    return temper.listOf(<T>[made()]);
  }
}

final class Ticks with Counting<String> {
  int _n;

  Ticks() : _n = 0;

  @override
  int get count => _n;

  @override
  set count(int c) {
    _n = c;
  }

  @override
  String made() => 'tick$_n';
}

abstract mixin class Sink<T> {
  int take(T e);
}

final class Names implements Sink<Tag> {
  @override
  int take(Tag e) {
    if (e.name == 'abc') {
      return 3;
    } else {
      return 0;
    }
  }
}

abstract mixin class Escapes {
  String escape(String? s);

  String escapeFlag(bool b) => escape(b ? 'T' : 'F');
}

final class Quoting with Escapes {
  @override
  String escape(String? s) => '\'${s == null ? 'null' : s}\'';
}

String? problem(int n) {
  final String? p = n == 0 ? null : temper.panic();
  return p;
}

String? message(int n) {
  final String? p =
      n == 0 ? null : n == 1 ? 'one' : n == 2 ? null : temper.panic();
  return p;
}

int sumParsed(List<String> xs) {
  var total = 0;
  {
    var i = 0;
    while (i < xs.length) {
      final String x = temper.listGet(xs, i);
      int n;
      int? held = null;
      try {
        held = temper.stringToInt32(x);
      } on temper.ParseException {
      }
      if (held == null) {
        i = (i + 1).toSigned(32);
        continue;
      } else {
        n = held;
      }
      total = (total + n).toSigned(32);
      i = (i + 1).toSigned(32);
    }
  }
  {
    final int length = xs.length;
    var i = 0;
    while (i < length) {
      final String x = temper.listGet(xs, i);
      i = (i + 1).toSigned(32);
      int m;
      int? held = null;
      try {
        held = temper.stringToInt32(x);
      } on temper.ParseException {
      }
      if (held == null) {
        continue;
      } else {
        m = held;
      }
      total = (total + temper.int32Mul(m, 10)).toSigned(32);
    }
  }
  return total;
}

int backwards(List<int> xs) {
  var t = 0;
  int i = xs.length;
  while (true) {
    i = (i - 1).toSigned(32);
    if (i < 0) {
      break;
    }
    t = (temper.int32Mul(t, 10) + temper.listGet<int>(xs, i)).toSigned(32);
  }
  return t;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _casing_last = Casing._named('last');
  _ticks = 0;
  final grid = Grid(2, const <double>[1.0, 2.0, 3.0, 4.0]);
  print(
    '${rows(grid.values, 2)} ${temper.float64ToString(half(3.0))} ${temper.float64ToString(cube(8.0))}',
  );
  print(temper.float64ToString(corner(grid)));
  print(temper.float64ToString(total(grid.values)));
  final String? none = text(0);
  final int? some = count(3);
  final String? part1 = none;
  final int? part2 = some;
  final string =
      '${part1 == null ? 'null' : part1} ${part2 == null ? 'null' : '$part2'} ';
  int? part3;
  final Grid? subject = maybe(0);
  part3 = subject == null ? null : subject.ncols;
  print('$string${part3 == null ? 'null' : '$part3'}');
  print('${maybe(1) != null} ${maybe(0) != null} ${Grid.parse('') == null}');
  print(Casing.first.toString());
  print(
    temper.listJoin(mapped(grid), ',', (double x) => temper.float64ToString(x)),
  );
  print(
    temper.listJoin(cubes(grid), ',', (double x) => temper.float64ToString(x)),
  );
  final Casing? left1 = casing(1);
  final string2 = '${left1 == null ? false : left1.eq(Casing.first)} ';
  final Casing? left2 = casing(0);
  final value = '$string2${left2 == null ? false : left2.eq(Casing.first)} ';
  final Casing? left3 = casing(0);
  final Casing? right1 = casing(0);
  print(
    '$value${!(left3 == null ? right1 == null : right1 == null ? false : left3.eq(right1))}',
  );
  print('${captured('')} ${captured('2.5')}');
  print('${bidi() != 'lookout'}');
  print(
    '${temper.compareStrings(word(1), word(2))} ${temper.compareStrings(word(2), word(1))} ${temper.compareStrings(word(2), word(3))}',
  );
  final String named = word(2);
  print('${named == word(3) && '$named!' != named}');
  final List<int> digits = const <int>[1, 2, 4, 3];
  print(
    '${byteAt(digits, true, 1)} ${byteAt(digits, false, 0)} ${ascending(digits)} ${firstDrop(digits)} ${sizeWith(digits)}',
  );
  print('${tickIf(true)} ${tickIf(false)} ${ticked()} ${tickWhile()}');
  final string4 = '${shapeName(shapeOf(1))} ${shapeName(shapeOf(2))} ${sizes(shapeOf(1)).length} ${sizes(shapeOf(2)).length} ';
  final int? part4 = Dot(1).grown;
  final string3 = '$string4${part4 == null ? 'null' : '$part4'} ';
  final int? part5 = Dot(3).grown;
  print(
    '$string3${part5 == null ? 'null' : '$part5'} ${_casing_last.toString()} ${Casing.first.marked}',
  );
  final carry = Carry(3);
  final string6 = '${carry.carrying} ${carry.state} ${Carry(0).carrying} ';
  final String? part6 = tagged().label;
  final string5 = '$string6${part6 == null ? 'null' : part6} ';
  final String? part7 = tagged('x').label;
  print(
    '$string5${part7 == null ? 'null' : part7} ${weight(42)} ${weight(60)}',
  );
  List<bool> flags;
  final b = <bool>[];
  b.add(true);
  b.add(false);
  flags = List<bool>.unmodifiable(b);
  final joiner = Joiner();
  joiner.addWord(Word('a'));
  joiner.addFlags(const <bool>[true]);
  joiner.addTexts(const <String>['x', 'y']);
  final List<String?> maybes = const <String?>[null, 'z'];
  joiner.addMaybes(maybes);
  print(joiner.out);
  final held = Held<Tag>(Tag('a'), null);
  final other = Held<Tag>(Tag('b'), held);
  final Held<Tag>? nobody = null;
  final string7 = '${held.toString()} ';
  Tag? subject2;
  final Held<Tag>? subject3 = other.next;
  subject2 = subject3 == null ? null : subject3.item;
  print(
    '$string7${(subject2 == null ? Tag('none') : subject2).toString()} ${sameHeld<Tag>(held, held)} ${sameHeld<Tag>(held, other)} ${sameHeld(nobody, nobody)} ${sameHeld<Tag>(nobody, held)}',
  );
  print(
    '${effectsOf('ab', 1, 2)} ${Bundle<String>(const <Effect<String>>[], '2').first} ${flags.length}',
  );
  final counter = Ticks();
  final Counting<String> stepper = counter;
  stepper.step();
  print(
    '${temper.listGet(stepper.step(), 0)} ${counter.count} ${Names().take(Tag('abc'))} ${Quoting().escapeFlag(true)}',
  );
  final String? subject4 = problem(0);
  final String? subject5 = message(1);
  final String? subject6 = message(2);
  print(
    '${subject4 == null ? 'none' : subject4} ${subject5 == null ? 'none' : subject5} ${subject6 == null ? 'none' : subject6} ${sumParsed(const <String>['1', 'x', '2'])} ${backwards(const <int>[1, 2, 3])}',
  );
}
