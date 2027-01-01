// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import 'shapes.dart' as shapes2;

final class Circle implements shapes2.Shape {
  final int r;

  const Circle(this.r);

  @override
  int area() => temper.int32Mul(temper.int32Mul(3, r), r);
}

int bump(int shapes) => (shapes + 1).toSigned(32);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('${shapes2.unit}');
  print('${shapes2.twice(21)}');
  final box = shapes2.Box<int>(3);
  final List<shapes2.Shape> squares = temper.listOf(
    <shapes2.Shape>[
      shapes2.Square(4),
      shapes2.Square(shapes2.unit),
      shapes2.Square.sized(5),
    ],
  );
  final int length = squares.length;
  var i = 0;
  while (i < length) {
    final shapes2.Shape s = temper.listGet(squares, i);
    i = (i + 1).toSigned(32);
    print('area ${s.area()}');
  }
  final List<shapes2.Shape> mixed =
      temper.listOf(<shapes2.Shape>[Circle(2), shapes2.Square(2)]);
  final int length2 = mixed.length;
  var i2 = 0;
  while (i2 < length2) {
    final shapes2.Shape s2 = temper.listGet(mixed, i2);
    i2 = (i2 + 1).toSigned(32);
    if (s2 is shapes2.Square) {
      print('a square of ${s2.area()}');
    } else {
      print('something else of ${s2.area()}');
    }
  }
  print('${bump(box.value)}');
}
