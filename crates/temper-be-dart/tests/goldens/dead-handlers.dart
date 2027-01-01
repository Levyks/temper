// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

int caught(int n) => (n + 1).toSigned(32);

int orElse(int n) => (n + 2).toSigned(32);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('${caught(1)}');
  print('${orElse(1)}');
  print('caught');
  print('or else');
}
