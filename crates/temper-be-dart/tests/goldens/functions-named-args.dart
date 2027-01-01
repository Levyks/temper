// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class Greet {
  Greet([String? message, bool? repeat]) {
    message ??= 'Hi!';
    repeat ??= false;
    print(message);
    if (repeat) {
      print(message);
    }
  }
}

late String _message;

String get message {
  $init();
  return _message;
}

set message(String value) {
  $init();
  _message = value;
}

late bool _repeat;

bool get repeat {
  $init();
  return _repeat;
}

set repeat(bool value) {
  $init();
  _repeat = value;
}

String changeRepeat() {
  repeat = true;
  return message;
}

bool changeMessage() {
  message = 'Namaste!';
  return repeat;
}

final class Person {
  final String name;
  final int age;

  const Person([String? name, int? age])
      : name = name ?? 'Alice',
        age = age ?? 40;

  @override
  String toString() => '{ class: Person, name: $name, age: $age }';

  void greet([String? greeting]) {
    greeting ??= 'Hi';
    print('$greeting, $name');
  }
}

final class CalcOptions {
  final int scale;
  final int origin;

  const CalcOptions([int? scale, int? origin])
      : scale = scale ?? 1,
        origin = origin ?? 0;
}

T calc<T>(int n, T Function(int item) transform, [CalcOptions? options]) {
  options ??= CalcOptions();
  final int origin = options.origin;
  final int scale = options.scale;
  return transform(temper.int32Mul((n - origin).toSigned(32), scale));
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  Greet();
  Greet('Bye!');
  Greet('Hola!', true);
  Greet('Salut!');
  Greet(null, true);
  Greet(null, true);
  final arg = true;
  Greet('Ni hao!', arg);
  _message = 'Hi!';
  _repeat = false;
  final bool arg2 = changeMessage();
  final String arg3 = changeRepeat();
  Greet(arg3, arg2);
  print(Person().toString());
  print(Person('Bob').toString());
  print(Person('Carrie', 50).toString());
  Person('Dan').greet('Hallo');
  print(calc<String>(2, (int n) => '$n'));
  print(calc<String>(2, (int n) => '$n', CalcOptions(3, 4)));
  print(calc<String>(2, (int n) => '$n', CalcOptions(3)));
  print(calc<String>(2, (int n) => '$n', CalcOptions(null, 4)));
  print(calc<String>(2, (int n) => '<$n>', CalcOptions(5)));
  calc<temper.Empty>(
    2,
    (int n) {
      print('$n');
      return temper.empty;
    },
    CalcOptions(-2),
  );
}
