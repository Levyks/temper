// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class Vec2 {
  final double x;
  final double y;

  const Vec2(this.x, this.y);

  @override
  String toString() {
    return '(${temper.float64ToString(x)}, ${temper.float64ToString(y)}) size squared ${temper.float64ToString(normSquared(this))}';
  }
}

double normSquared(Vec2 vec) => vec.x * vec.x + vec.y * vec.y;

final List<Vec2> unitVecs =
    temper.listOf(<Vec2>[Vec2(1.0, 0.0), Vec2(0.0, 1.0)]);

final class KeptForHost {
  final int n;

  const KeptForHost(this.n);
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
