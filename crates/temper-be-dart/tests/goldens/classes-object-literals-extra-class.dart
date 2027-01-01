// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

abstract mixin class Stringable {
  @override
  String toString();
}

final class Circle implements Stringable {
  final int radius;

  const Circle(this.radius);

  @override
  String toString() => 'Circle of radius $radius';
}

final class Rectangle {
  final int width;
  final int height;

  const Rectangle(this.width, this.height);
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
