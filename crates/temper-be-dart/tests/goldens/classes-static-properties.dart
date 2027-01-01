// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

late final String _simple_value;

final class Simple {
  final String name;

  const Simple(this.name);

  static const Simple simon = Simple('foo');

  static String get value {
    $init();
    return _simple_value;
  }

  static const int other = 22;
}

final class C {
  static void sayHi() {
    print(C._compose('C', '\'hi.\''));
  }

  static String _compose(String subject, String message) =>
      '$subject says $message';
}

abstract mixin class I {
  static void sayBye() {
    print('I says \'bye.\'');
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
  _simple_value = Simple.simon.name;
  print('Simple.simon.name is ${Simple.simon.name}');
  print('Simple.value is $_simple_value');
  print('Simple.other is ${Simple.other}');
  C.sayHi();
  I.sayBye();
}
