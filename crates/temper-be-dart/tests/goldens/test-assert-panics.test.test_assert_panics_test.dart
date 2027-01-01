// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

sealed class AtException extends temper.TemperException {}

final class Unlucky extends AtException {
  @override
  String get message => 'unlucky';
}

int at(List<int> ls, int i) => temper.listGet(ls, i);

/// Throws a [Unlucky].
int lucky(List<int> ls, int i) {
  if (i == 99) {
    throw Unlucky();
  }
  return at(ls, i);
}

abstract mixin class Shape {}

final class Square implements Shape {}

final class Circle implements Shape {}

int divide(int a, int b) => temper.int32Div(a, b);

int remainder(int a, int b) => temper.intMod(a, b);

Square squared(Shape s) => temper.cast<Square>(s);

void main() {
  unit.test('passes before', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int actual = at(const <int>[1, 2], 1);
      final expected = 2;
      test.assert_(
        actual == expected,
        () => 'expected at([1, 2], 1) == ($expected) not ($actual)',
      );
    });
  });
  unit.test('passes when the block panics', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() => at(const <int>[1, 2], 5));
      test.assertPanics(() => temper.panic());
    });
  });
  unit.test('passes when division by zero or a cast panics', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() => divide(1, 0));
      test.assertPanics(() => remainder(1, 0));
      test.assertPanics(() => squared(Circle()));
      squared(Square());
      final int actual = divide(-7, 2);
      final expected = -3;
      test.assert_(
        actual == expected,
        () => 'expected divide(-7, 2) == ($expected) not ($actual)',
      );
    });
  });
  unit.test('passes past an orelse', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() {
        int n;
        try {
          n = lucky(const <int>[1, 2], 5);
        } on Unlucky {
          n = -1;
        }
        test.assert_(n == -1, () => 'caught by an orelse');
      });
    });
  });
  unit.test('passes when the block panics for an error', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() {
        try {
          lucky(const <int>[1, 2], 99);
        } on Unlucky catch (failure) {
          temper.panic('panic', failure);
        }
      });
    });
  });
  unit.test('fails when the block returns', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() => at(const <int>[1, 2], 0));
    });
  });
  unit.test('fails with its message', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(
        () => at(const <int>[1, 2], 1),
        'reading index 1 panics',
      );
    });
  });
  unit.test('goes on after failing', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() => at(const <int>[1, 2], 0));
      test.assert_(false, () => 'went on');
    });
  });
  unit.test('nests', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() {
        test.assertPanics(() => temper.panic());
        test.assertPanics(() => at(const <int>[1, 2], 0), 'inner returns');
        temper.panic();
      });
    });
  });
  unit.test('keeps what the block changed', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      var n = 0;
      test.assertPanics(() {
        n = (n + 1).toSigned(32);
        temper.panic();
      });
      test.assert_(n == 1, () => 'lost the change');
    });
  });
  unit.test('fails on a panic after the block', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() => temper.panic());
      at(const <int>[1, 2], 7);
    });
  });
  unit.test('ends on a fail in the block', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() => test.fail('failed inside'));
      test.fail('swallowed');
    });
  });
  unit.test('fails when its body throws', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      lucky(const <int>[1, 2], 99);
    });
  });
  unit.test('fails when its body throws a core error', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int i = temper.stringToInt32('x');
      lucky(const <int>[1, 2], i);
    });
  });
  unit.test('passes after', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int actual = lucky(const <int>[1, 2], 0);
      final expected = 1;
      test.assert_(
        actual == expected,
        () => 'expected lucky([1, 2], 0) == ($expected) not ($actual)',
      );
    });
  });
}
