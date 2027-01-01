// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class Named {
  final String name;

  const Named(this.name);
}

bool isNull<T>(T x) {
  $init();
  return x == null;
}

T orElse<T>(T x, T y) {
  $init();
  if (x == null) {
    return y;
  } else {
    return x;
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
  print('${isNull<String?>(null)} ${isNull<String?>('a')} ${isNull('a')}');
  print('${isNull<int?>(null)} ${isNull<int?>(1)} ${isNull(1)}');
  print('${isNull<Named?>(null)} ${isNull(Named('n'))}');
  final String? subject = orElse<String?>(null, 'y');
  print(subject == null ? 'null' : subject);
  final string = '${orElse('x', 'y')} ';
  final int? subject2 = orElse<int?>(null, 2);
  print('$string${subject2 == null ? -1 : subject2}');
}
