/// Temper's connected Counter class, with the members Temper would
/// generate.
final class Counter {
  int _total = 0;

  void add(int i) => _total += i;

  int total() => _total;
}

/// Temper's connected Doubler class, with the members Temper would
/// generate.
final class Doubler {
  int twice(int i) => i * 2;
}
