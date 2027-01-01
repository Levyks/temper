// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class Shape {
  int get size;
}

final class Dot implements Shape {
  @override
  final int size;

  const Dot(this.size);
}

final class Line implements Shape {
  @override
  final int size;

  const Line(this.size);
}

Shape shapeOf(int n) {
  if (n > 1) {
    return Line(n);
  } else {
    return Dot(n);
  }
}

String named(Shape s) {
  final String name = s is Dot ? 'dot' : s is Line ? 'line' : temper.panic();
  return name;
}

String pair(Shape s, Shape t) {
  if (s is Dot) {
    if (t is Dot) {
      return 'dd';
    } else if (t is Line) {
      return 'dl';
    } else {
      temper.panic();
    }
  } else if (s is Line) {
    return 'l';
  } else {
    temper.panic();
  }
}

int doubled(int n) => temper.int32Mul(n, 2);

int code(Shape s, bool early) {
  if (early) {
    return s is Dot ? 1 : s is Line ? 2 : temper.panic();
  }
  if (s.size > 1) {
    if (s is Dot) {
      return 10;
    } else if (s is Line) {
      return 20;
    } else {
      temper.panic();
    }
  } else {
    return doubled(s is Dot ? 3 : s is Line ? 4 : temper.panic());
  }
}

final class Namer {
  String name(Shape s) {
    if (s is Dot) {
      return 'a dot';
    } else if (s is Line) {
      return 'a line';
    } else {
      temper.panic();
    }
  }
}

sealed class Body {}

final class Sheet implements Body {}

final class Wire implements Body {}

sealed class Solid implements Body {}

final class Cube implements Solid {}

final class Ball implements Solid {}

String kind(Body? b) {
  if (b == null) {
    return 'none';
  } else if (b is Sheet || b is Wire) {
    return 'thin';
  } else if (b is Cube) {
    return 'cube';
  } else if (b is Ball) {
    return 'ball';
  } else {
    temper.panic();
  }
}

sealed class Outcome<T> {}

final class Done<T> implements Outcome<T> {
  final T value;

  const Done(this.value);
}

final class Failed<T> implements Outcome<T> {
  final String why;

  const Failed(this.why);
}

String told(Outcome<int> o) {
  if (o is Done<int>) {
    return 'done ${o.value}';
  } else if (o is Failed<int>) {
    return o.why;
  } else {
    temper.panic();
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
  final Shape dot = shapeOf(1);
  final Shape line = shapeOf(2);
  print('${named(dot)} ${named(line)} ${pair(dot, line)} ${pair(line, dot)}');
  print(
    '${code(line, true)} ${code(dot, false)} ${code(line, false)} ${Namer().name(line)}',
  );
  print('${kind(null)} ${kind(Wire())} ${kind(Cube())} ${kind(Ball())}');
  print('${told(Done<int>(7))}, ${told(Failed<int>('failed'))}');
}
