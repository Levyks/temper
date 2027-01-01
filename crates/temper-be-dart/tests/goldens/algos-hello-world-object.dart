// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class C {
  final String x;
  final String y;

  const C(this.x, this.y);

  void echo(String input) {
    print(input);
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
  final c = C('Hello', 'World');
  print('${c.x}, ${c.y}!');
  c.echo('Hello World, again!');
}
