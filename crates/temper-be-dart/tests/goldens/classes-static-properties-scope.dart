// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class Simple {
  static const String value = 'foo';
  static const String other = 'bar';
}

String readSimpleValue() => Simple.value;

String readSimpleOther() => Simple.other;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('Simple.value is ${readSimpleValue()}');
  print('Simple.other is ${readSimpleOther()}');
}
