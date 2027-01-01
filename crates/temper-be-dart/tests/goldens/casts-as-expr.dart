// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

abstract mixin class Apple {
  String get name;
}

final class Fuji implements Apple {
  @override
  String get name => 'Fuji';
}

final class Gala implements Apple {
  @override
  String get name => 'Gala';
}

String describe(Object? v) {
  if (v != null && v is Fuji) {
    return 'Fuji ${(v as Fuji).name}';
  }
  if (v != null && v is Apple) {
    return (v as Apple).name;
  } else {
    return 'other';
  }
}

const Object thing2 = 'two';
const Object thing1 = 1;
const Object thing0 = false;
const Object thing3 = 3.14;
bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  Apple? x;
  x = Fuji();
  print(temper.cast<Apple>(x).name);
  print(temper.cast<Fuji>(x).name);
  x = Gala();
  print(x != null && x is Fuji ? temper.cast<Fuji>(x).name : 'Cast failed!');
  final Object? y = x;
  print(temper.cast<Apple>(y).name);
  print(temper.cast<Gala>(y).name);
  x = null;
  print(x != null ? 'Tasty nothing.' : 'Was null!');
  print(describe(Fuji()));
  print(describe(Gala()));
  print(describe(thing2));
  print(describe(thing1));
  print(describe(null));
}
