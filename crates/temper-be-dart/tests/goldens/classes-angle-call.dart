// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

Type whatever(int n) {
  if (n == 0) {
    print('0');
  }
  return temper.typeOf<void>();
}

final class Classy {
  final int index;

  const Classy(this.index);

  static T first<T>(List<T> things) {
    final T thing = temper.listGet(things, 0);
    return thing;
  }

  T indexed<T>(List<T> things) {
    final T thing = temper.listGet(things, index);
    return thing;
  }
}

T lastOf<T>(List<T> things) {
  final T thing = temper.listGet(things, (things.length - 1).toSigned(32));
  return thing;
}

final class Picker {
  T pick<T>(List<T> things) => lastOf(things);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  whatever(1);
  final List<String> someThings = const <String>['a', 'b'];
  final String first = Classy.first(someThings);
  final String second = Classy(1).indexed(someThings);
  print('Some things: $first, $second');
  print('Picked: ${Picker().pick(someThings)}');
}
