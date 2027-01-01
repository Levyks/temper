// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

void hello(String how) {
  print('Called $how!');
}

typedef StringSink = void Function(String s);

void callIt(StringSink f) {
  f('by a function');
}

final class DelayedFunction {
  final StringSink _f;

  const DelayedFunction(StringSink f) : _f = f;

  void callIt() {
    _f('from a method');
  }
}

bool isOdd(int i) {
  if (i == 0) {
    return false;
  } else {
    return isEven((i - 1).toSigned(32));
  }
}

bool isEven(int i) {
  if (i == 0) {
    return true;
  } else {
    return isOdd((i - 1).toSigned(32));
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
  hello('directly');
  callIt(hello);
  DelayedFunction(hello).callIt();
  print('Is 5 even? ${isEven(5)}');
  print('Is 6 even? ${isEven(6)}');
}
