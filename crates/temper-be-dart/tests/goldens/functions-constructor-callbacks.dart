// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class Hi<T> {
  final T Function(T item) ha;

  const Hi(this.ha);
}

Hi<T> makeHi<T>(T Function(T item) ha) => Hi<T>(ha);

Hi<int> newIntHi(int j) => Hi<int>((int i) => (i + j).toSigned(32));

Hi<int> makeIntHi(int j) => makeHi<int>((int i) => (i + j).toSigned(32));

/// Does nothing: this module's top-level code only makes values.
void $init() {}
