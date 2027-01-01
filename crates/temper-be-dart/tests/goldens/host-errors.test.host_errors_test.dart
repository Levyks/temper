// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:collection' as collection;

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/regex.dart' as regex;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

sealed class Problem extends temper.TemperException {}

final class Oops extends Problem {
  @override
  String get message => 'oops';
}

/// Throws a [Oops].
int at(int i) {
  if (i == 99) {
    throw Oops();
  }
  return i;
}

List<int> built() {
  final lb = <int>[];
  lb.add(1);
  return lb;
}

/// Throws a [Oops].
int read(List<int> ls, int i) => temper.listGet(ls, at(i));

/// Throws a [Oops].
int write(List<int> lb, int i) {
  temper.listSet(lb, at(i), 3);
  return lb.length;
}

/// Throws a [Oops].
int insert(List<int> lb, int i) {
  temper.listAddAt(lb, 2, at(i));
  return lb.length;
}

/// Throws a [Oops].
int removeLast(List<int> lb, int i) {
  at(i);
  return temper.listRemoveLast(lb);
}

/// Throws a [Oops].
int removeFirst(collection.Queue<int> d, int i) {
  at(i);
  return temper.queueRemoveFirst(d);
}

/// Throws a [Oops].
int sum(List<int> ls, int i) {
  at(i);
  return temper.listReduce(ls, (int a, int b) => (a + b).toSigned(32));
}

/// Throws a [Oops].
int codeAt(String s, int i) {
  at(i);
  return temper.stringGet(s, s.length);
}

/// Throws a [Oops].
String replaced(int i) {
  at(i);
  return regex.CodePoints('b').compiled().replace(
    'abc',
    (regex.Match match) => temper.listGet(const <String>['x'], i),
  );
}

/// Throws a [Oops].
int divided(int n) {
  at(n);
  return temper.int32Div(10, n);
}

/// Throws a [Oops].
int remainder(int n) {
  at(n);
  return temper.intMod(10, n);
}

abstract mixin class Shape {}

final class Square implements Shape {
  final int side;

  const Square(this.side);
}

final class Circle implements Shape {}

temper.Generator<int> generated(temper.Generator<int> Function() make) =>
    make();

void main() {
  unit.test('list read', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = read(const <int>[1, 2], 5);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('list read at the end', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final List<int> ls = const <int>[1, 2];
      int r;
      try {
        r = read(ls, ls.length);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('negative index', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = read(built(), -1);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('set', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = write(built(), 5);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('set at the end', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final List<int> lb = built();
      int r;
      try {
        r = write(lb, lb.length);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('insert', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = insert(built(), 5);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('insert past the end', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final List<int> lb = built();
      int r;
      try {
        r = insert(lb, (lb.length + 1).toSigned(32));
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('insert at the end appends', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final List<int> lb = built();
      int n;
      try {
        n = insert(lb, lb.length);
      } on Oops {
        n = -1;
      }
      test.assert_(
        n == 2 && temper.listGet(lb, 1) == 2,
        () => 'didn\'t append',
      );
    });
  });
  unit.test('remove last', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = removeLast(<int>[], 0);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('remove first', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = removeFirst(collection.Queue<int>(), 0);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('reduce', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = sum(const <int>[], 0);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('string read', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = codeAt('ab', 0);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('replace callback', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      String r;
      try {
        r = replaced(3);
      } on Oops {
        r = '';
      }
      test.assert_(r != '', () => 'caught');
    });
  });
  unit.test('division by zero', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = divided(0);
      } on Oops {
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('division by zero in a generic call', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      List<int> d;
      try {
        d = temper.listMap(
          const <String>['0'],
          (String t) => divided(temper.stringToInt32(t)),
        );
      } on Exception catch (e1) {
        if (e1 is! Problem && e1 is! temper.CoreException) {
          rethrow;
        }
        d = const <int>[-1];
      }
      test.assert_(temper.listGet(d, 0) != -1, () => 'caught');
    });
  });
  unit.test('remainder by zero', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int r;
      try {
        r = remainder(0);
      } on Oops catch (e) {
        print('caught ${temper.errorMessage(e)}');
        r = -1;
      }
      test.assert_(r != -1, () => 'caught');
    });
  });
  unit.test('failed cast', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final List<Shape> shapes = temper.listOf(<Shape>[Square(2), Circle()]);
      int total;
      try {
        final int side = temper.cast<Square>(temper.listGet(shapes, 1)).side;
        total = (temper.stringToInt32('2') + at(side)).toSigned(32);
      } on Exception catch (e) {
        if (e is! temper.CoreException && e is! Problem) {
          rethrow;
        }
        print('caught ${temper.errorMessage(e)}');
        total = -1;
      }
      test.assert_(total != -1, () => 'caught');
    });
  });
  unit.test('generator step', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final temper.Generator<int> outOfBounds = generated(
        () => temper.Generator<int>(() sync* {
          try {
            final List<int> ls = const <int>[1];
            try {
              yield temper.listGet(ls, 0);
              yield temper.listGet(ls, 5);
              throw Oops();
            } on Oops {
              yield -1;
            }
            throw Oops();
          } on Oops catch (caught) {
            throw temper.withCause(temper.BrokenGenerator(), caught);
          }
        }),
      );
      try {
        outOfBounds.next();
      } on temper.BrokenGenerator {
      }
      temper.GeneratorResult<int>? r;
      try {
        r = outOfBounds.next();
      } on temper.BrokenGenerator catch (e) {
        print('caught ${temper.errorMessage(e)}');
        r = null;
      }
      test.assert_(r != null, () => 'caught');
    });
  });
}
