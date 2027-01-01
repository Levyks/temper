// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

T? firstOrNull<T>(List<T> ls) {
  $init();
  if (ls.isEmpty) {
    return null;
  } else {
    return temper.listGet(ls, 0);
  }
}

final class Slot<T> {
  final T value;

  const Slot(this.value);

  T? kept(bool keep) {
    if (keep) {
      return value;
    } else {
      return null;
    }
  }
}

final class Named {
  final String name;

  const Named(this.name);
}

T withDefault<T>(T x, [T? y]) {
  $init();
  final T y2 = y ?? x;
  return y2;
}

MapEntry<A, B?> halfNamed<A, B extends Named>(A a) => MapEntry<A, B?>(a, null);

sealed class NullableGenericsException extends temper.TemperException {}

final class Absent extends NullableGenericsException {
  @override
  String get message => 'absent';
}

/// Throws a [Absent].
T known<T>(T? x) {
  if (x == null) {
    throw Absent();
  }
  return x;
}

int? positive(int n) {
  if (n > 0) {
    return n;
  } else {
    return null;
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
  final List<String?> strings = const <String?>[null, 'b'];
  final List<String?> noStrings = const <String?>[];
  final List<int?> ints = const <int?>[null, 2];
  final String? a = firstOrNull<String?>(strings);
  final String? b = firstOrNull<String?>(noStrings);
  final int? c = firstOrNull<int?>(ints);
  print('${a == null} ${b == null} ${c == null}');
  final String? subject = firstOrNull<String>(const <String>['x']);
  print(subject == null ? 'none' : subject);
  final int? subject2 = firstOrNull<int?>(temper.listSlice(ints, 1, 2));
  final string = '${subject2 == null ? -1 : subject2} ';
  final int? subject3 = firstOrNull<int>(const <int>[3]);
  print('$string${subject3 == null ? -1 : subject3}');
  final slot = Slot<String?>(null);
  print('${slot.kept(true) == null} ${slot.kept(false) == null}');
  final String? subject4 = Slot<String?>('s').kept(true);
  print(subject4 == null ? 'none' : subject4);
  final List<Named?> nameds = const <Named?>[null];
  final List<Named> noNameds = const <Named>[];
  final Named? n = firstOrNull<Named>(temper.listOf(<Named>[Named('n')]));
  final value1 = '${firstOrNull<Named?>(nameds) == null} ${firstOrNull(noNameds) == null} ';
  final String? subject5 = n == null ? null : n.name;
  print('$value1${subject5 == null ? 'none' : subject5}');
  String? subject6;
  final Named? subject7 = firstOrNull(noNameds);
  subject6 = subject7 == null ? null : subject7.name;
  print(subject6 == null ? 'none' : subject6);
  final String? none = null;
  final String? subject8 = withDefault<String?>('a', none);
  print(subject8 == null ? 'null' : subject8);
  final String? subject9 = withDefault<String?>('a', 'b');
  print(subject9 == null ? 'null' : subject9);
  final String? subject10 = withDefault<String?>('a');
  print(subject10 == null ? 'null' : subject10);
  final int? subject11 = withDefault<int?>(1, null);
  print('${subject11 == null ? -1 : subject11}');
  print('${withDefault('c')} ${withDefault<int>(4, 5)}');
  final MapEntry<int, Named?> halfThree = halfNamed<int, Named>(3);
  final MapEntry<int, Named?> halfMade = halfNamed<int, Named>(9);
  print(
    '${halfThree.key} ${halfThree.value == null} ${halfMade.value == null}',
  );
  Named got;
  try {
    got = known(halfThree.value);
  } on Absent {
    got = Named('bubbled');
  }
  int minus;
  try {
    minus = known(positive(0));
  } on Absent {
    minus = -1;
  }
  print('${known<Named>(Named('n')).name} ${got.name} ${known<int>(2)} $minus');
}
