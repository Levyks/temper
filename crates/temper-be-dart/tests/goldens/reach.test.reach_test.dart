// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:reach/src/reach.dart' as reach;
import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

abstract mixin class TestShape {
  int area();
}

final class TestSquare implements TestShape {
  final int side;

  const TestSquare(this.side);

  @override
  int area() => temper.int32Mul(side, side);
}

final int testFactor = temper.int32Mul(reach.base, 2);

int forTests(int n) => temper.int32Mul(n, testFactor);

int testCount = 0;

void addArea(TestShape shape) {
  testCount = (testCount + shape.area()).toSigned(32);
}

bool _started2 = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started2) {
    return;
  }
  _started2 = true;
  reach.$init();
}

void main() {
  unit.test('test parts', () {
    $init();
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final TestShape shape = TestSquare(forTests(2));
      addArea(shape);
      testCount = (testCount + shape.area()).toSigned(32);
      {
        final int actual = testCount;
        final expected = 32;
        test.assert_(
          actual == expected,
          () => 'expected testCount == ($expected) not ($actual)',
        );
      }
      {
        final int actual = reach.checked;
        final expected = 3;
        test.assert_(
          actual == expected,
          () => 'expected checked == ($expected) not ($actual)',
        );
      }
      {
        final int actual = reach.shownCount;
        final expected = 2;
        test.assert_(
          actual == expected,
          () => 'expected shownCount == ($expected) not ($actual)',
        );
      }
      reach.shownCount = 0;
      reach.shown(0);
      {
        final int actual = reach.shownCount;
        final expected = 1;
        test.assert_(
          actual == expected,
          () => 'expected shownCount == ($expected) not ($actual)',
        );
      }
    });
  });
}
