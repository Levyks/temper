// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class State {
  final int id;

  const State(this.id);
}

final class Engine {
  final int n;

  const Engine(this.n);
}

final class Parts {
  final int count;

  const Parts(this.count);
}

const int firstId = 1;

final class Spot {
  final int x;
  final int y;

  const Spot(this.x, this.y);
}

final class Tag {
  final String? name;
  final int size;

  const Tag(this.name, [int? size]) : size = size ?? 1;

  int with_(int n) => (size + n).toSigned(32);
}

final class Both<T> {
  final T first;
  final T second;

  const Both(this.first, this.second);
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
