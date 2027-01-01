// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:asserts/src/asserts.dart' as asserts;
import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

final class TestHelper {
  final int i;
  final int j;

  const TestHelper(this.i, this.j);
}

void assertMoreThings(
  testing.Test t,
  TestHelper helper,
  List<List<String>> strings,
) {
  var i = 0;
  while (i < strings.length) {
    var j = 0;
    while (j < temper.listGet(strings, i).length) {
      {
        final int actual = helper.i;
        final int expected = helper.j;
        t.assert_(
          actual == expected,
          () => 'expected helper.i == ($expected) not ($actual)',
        );
      }
      final String s = temper.listGet(temper.listGet(strings, i), j);
      {
        final String actual = s;
        final expected = 'hi';
        t.assert_(
          actual == expected,
          () => 'expected s == ($expected) not ($actual)',
        );
      }
      j = (j + 1).toSigned(32);
    }
    i = (i + 1).toSigned(32);
  }
}

int sumOf(TestHelper helper) => (helper.i + helper.j).toSigned(32);

int keptForTests(TestHelper helper) => sumOf(helper);

void main() {
  unit.test('a test case', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_(
        asserts.normSquared(asserts.Vec2(0.0, 0.0)).compareTo(0.0) == 0,
        () => 'Oh noes',
      );
    });
  });
  unit.test('a failing test', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_(false, () => 'because it\'s wrong');
      final helper = TestHelper(3, 2);
      assertMoreThings(test, helper, const <List<String>>[<String>['bye']]);
    });
  });
  unit.test('exported', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final vec = asserts.Vec2(1.5, 2.5);
      final String actual = vec.toString();
      final expected = '(1.5, 2.5) size squared 8.5';
      test.assert_(
        actual == expected,
        () => 'expected vec.toString() == ($expected) not ($actual)',
      );
    });
  });
  unit.test('module values', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int length = asserts.unitVecs.length;
      var i = 0;
      while (i < length) {
        final asserts.Vec2 vec = temper.listGet(asserts.unitVecs, i);
        i = (i + 1).toSigned(32);
        final double actual = asserts.normSquared(vec);
        final expected = 1.0;
        test.assert_(
          actual.compareTo(expected) == 0,
          () => 'expected normSquared(vec) == (${temper.float64ToString(expected)}) not (${temper.float64ToString(actual)})',
        );
      }
    });
  });
}
