// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

void say(String message) {
  print(message);
}

final class Something {
  final String _message;

  const Something(String message) : _message = message;

  void sayMessage() {
    say(_message);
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
  final something = Something('Hello, World!');
  something.sayMessage();
}
