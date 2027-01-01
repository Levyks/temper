// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

void reportLength<T>(List<T> list) {
  print('Length: ${list.length}');
}

void reportSplit(String string, String sep) {
  final List<String> strings = temper.stringSplit(string, sep);
  final len = '${strings.length}';
  print('Split ${temper.listJoin(strings, ', ', (String x) => x)} - $len');
}

void something(void Function(List<String> item) callback) {
  callback(const <String>['Called', 'with', 'listed.']);
}

void runSomething() {
  something(
    (List<String> words) => print(
      temper.listJoin(words, ' ', (String word) => word),
    ),
  );
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  reportLength<Object>(const <Object>[4, 5, 6]);
  final List<int> ls = temper.listSorted(
    const <int>[5, 6, 7, 8, 9, 0, 1, 2, 3, 4],
    (int i, int j) => (i - j).toSigned(32),
  );
  print('All  ${temper.listJoin(ls, ', ', (int x) => '$x')}');
  print(
    'Even ${temper.listJoin(temper.listFilter(ls, (int x) => x & 1 == 0), ', ', (int x) => '$x')}',
  );
  print(
    'Odd  ${temper.listJoin(temper.listFilter(ls, (int x) => x & 1 != 0), ', ', (int x) => '$x')}',
  );
  print(
    'Neg  ${temper.listJoin(temper.listMap(ls, (int x) => (-x).toSigned(32)), ', ', (int x) => '$x')}',
  );
  final List<int> listed = ls;
  print(
    'Neg  ${temper.listJoin(temper.listMap(listed, (int x) => (-x).toSigned(32)), ', ', (int x) => '$x')}',
  );
  final List<int> listedList = List<int>.unmodifiable(listed);
  print('Listed list length is ${listedList.length}');
  print('Looping');
  final int n = ls.length;
  {
    var i = 0;
    while (i < n) {
      print('  ${temper.listGet(ls, i)}');
      i = (i + 1).toSigned(32);
    }
  }
  reportSplit('a ; b ; c', ' ; ');
  reportSplit('def', '');
  reportSplit(' g  h i', ' ');
  reportSplit(' ', ' ');
  reportSplit('', ' ');
  reportSplit('', '');
  reportSplit('🌍', '');
  final List<List<String>> triangleOfFooBar = List<List<String>>.of(
    temper.listMap(
      const <List<String>>[
        <String>[],
        <String>['bar'],
        <String>['bar', 'baz'],
        <String>['bar', 'baz', 'boo'],
        <String>['bar', 'baz', 'boo', 'far'],
        <String>['bar', 'baz', 'boo', 'far', 'faz'],
        <String>['far', 'faz', 'foo', 'bar', 'baz', 'boo'],
      ],
      (List<String> list) {
        final List<String> builder = List<String>.of(list);
        temper.listSort(
          builder,
          (String a, String b) => temper.compareStrings(a, b),
        );
        return builder;
      },
    ),
  );
  {
    var j = 0;
    while (j < triangleOfFooBar.length) {
      final List<String> row = temper.listGet(triangleOfFooBar, j);
      print('Fwd  [${temper.listJoin(row, ' ', (String x) => x)}]');
      temper.listReverse(row);
      j = (j + 1).toSigned(32);
    }
  }
  temper.listReverse(triangleOfFooBar);
  var j2 = 0;
  while (j2 < triangleOfFooBar.length) {
    final List<String> row2 = temper.listGet(triangleOfFooBar, j2);
    print('Back [${temper.listJoin(row2, ' ', (String x) => x)}]');
    j2 = (j2 + 1).toSigned(32);
  }
  final messageBuilder = <String>[];
  messageBuilder.add('hello');
  temper.listSet(messageBuilder, 0, 'hi');
  temper.listAddAll(messageBuilder, const <String>['there', 'y\'all']);
  temper.listAddAt(messageBuilder, 'say', 0);
  final List<String> copyThat = List<String>.of(messageBuilder);
  temper.listAddAll(messageBuilder, const <String>['more', 'than'], 1);
  temper.listAddAll(copyThat, messageBuilder);
  print(temper.listJoin(messageBuilder, ' ', (String x) => x));
  print(
    temper.listJoin(
      temper.listSorted(
        copyThat,
        (String a, String b) => temper.compareStrings(b, a),
      ),
      ' ',
      (String x) => x,
    ),
  );
  print(temper.listJoin(copyThat, ' ', (String x) => x));
  final String oldLast = temper.listRemoveLast(copyThat);
  print(
    'Removed $oldLast so ${temper.listJoin(copyThat, ' ', (String x) => x)}',
  );
  final List<String> nextLast =
      temper.listSplice(copyThat, (copyThat.length - 1).toSigned(32), 1);
  final List<String> oldWords = temper.listSplice(copyThat, 4, 3, nextLast);
  temper.listSplice(copyThat, null, 0, oldWords);
  temper.listSplice(
    copyThat,
    copyThat.length,
    null,
    const <String>['and', 'the', 'end'],
  );
  print(temper.listJoin(copyThat, ' ', (String x) => x));
  temper.listSplice(copyThat, null, null, const <String>['gone']);
  print(temper.listJoin(copyThat, ' ', (String x) => x));
  final List<String> pastEnd =
      temper.listSplice(copyThat, (copyThat.length + 5).toSigned(32), 1);
  temper.listSplice(copyThat, -3, 0, const <String>['first']);
  print('${pastEnd.length} ${temper.listJoin(copyThat, ' ', (String x) => x)}');
  messageBuilder.clear();
  messageBuilder.add('Bye');
  print(temper.listJoin(messageBuilder, ' ', (String x) => x));
  var i2 = -2;
  while (i2 <= 10) {
    print(
      'Slice($i2, ${(i2 + 2).toSigned(32)}): [${temper.listJoin(temper.listSlice(ls, i2, (i2 + 2).toSigned(32)), ', ', (int x) => '$x')}]',
    );
    i2 = (i2 + 1).toSigned(32);
  }
  print('Outside fallback: ${temper.listGetOr(ls, ls.length, 123)}');
  {
    String booleanToString(bool b) => '$b';
    List<bool> ls2 = const <bool>[true, false];
    String joined = temper.listJoin(ls2, ', ', booleanToString);
    List<bool> inverted = temper.listMap(ls2, (bool b) => !b);
    String joinedAndInverted = temper.listJoin(inverted, ', ', (bool b) {
      if (b) {
        return 'not false';
      } else {
        return 'not true';
      }
    });
    print('list = [$joined]');
    print('list (each inverted) = [$joinedAndInverted]');
    List<bool> onlyTrue = temper.listFilter(ls2, (bool b) => b);
    List<bool> onlyFalse = temper.listFilter(ls2, (bool b) => !b);
    print(
      'list (== true only) = [${temper.listJoin(onlyTrue, ', ', booleanToString)}]',
    );
    print(
      'list (== false only) = [${temper.listJoin(onlyFalse, ', ', booleanToString)}]',
    );
  }
  {
    final List<double> sizes = const <double>[0.25, 3.0];
    final List<String> labels = temper.listMap(sizes, (double f) {
      if (f.compareTo(1.0) < 0) {
        return 'small';
      } else {
        return 'big';
      }
    });
    print('sizes = [${temper.listJoin(labels, ', ', (String s) => s)}]');
  }
  runSomething();
  {
    final aListBuilder = <String>[];
    aListBuilder.add('first');
    final List<String> builtFirst = List<String>.unmodifiable(aListBuilder);
    aListBuilder.add('second');
    final List<String> builtSecond = List<String>.unmodifiable(aListBuilder);
    aListBuilder.add('third');
    print(
      'builtFirst has ${temper.listJoin(builtFirst, ', ', (String s) => s)}',
    );
    print(
      'builtSecond has ${temper.listJoin(builtSecond, ', ', (String s) => s)}',
    );
  }
}
