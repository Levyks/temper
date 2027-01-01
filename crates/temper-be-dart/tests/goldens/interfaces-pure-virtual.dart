// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

abstract mixin class Greeter {
  void greet();
}

final class HiGreeter implements Greeter {
  @override
  void greet() {
    print('Hi, virtually!');
  }
}

abstract mixin class Wrapper<T> {
  T wrap(T item);
}

final class Box {
  final String label;

  const Box(this.label);
}

final class BoxWrapper implements Wrapper<Box> {
  @override
  Box wrap(Box item) {
    item = Box('[${item.label}]');
    return item;
  }
}

final class IntWrapper implements Wrapper<int> {
  @override
  int wrap(int item) => (item + 1).toSigned(32);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final Greeter greeter = HiGreeter();
  greeter.greet();
  final Wrapper<Box> boxWrapper = BoxWrapper();
  final Wrapper<int> intWrapper = IntWrapper();
  print(boxWrapper.wrap(Box('box')).label);
  print('${intWrapper.wrap(41)}');
}
