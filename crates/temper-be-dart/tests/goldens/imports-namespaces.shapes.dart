// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

const int unit = 1;

int twice(int x) => temper.int32Mul(x, 2);

final class Box<T> {
  final T value;

  const Box(this.value);
}

abstract mixin class Shape {
  int area();
}

final class Square implements Shape {
  final int side;

  const Square(this.side);

  @override
  int area() => temper.int32Mul(side, side);

  static Square sized(int side) => Square(side);
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
