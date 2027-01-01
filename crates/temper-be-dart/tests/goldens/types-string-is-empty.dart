// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final emptyString = '';
  final foo = 'foo';
  print(
    emptyString.isEmpty ? 'emptyString is empty' : 'emptyString is not empty',
  );
  print(foo.isEmpty ? 'foo is empty' : 'foo is not empty');
}
