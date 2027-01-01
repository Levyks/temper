import 'package:collection/collection.dart';

/// Temper's connected Bitset class, with the members Temper would
/// generate.
final class Bitset {
  final EqualitySet<int> _bits = EqualitySet(const DefaultEquality());

  void add(int i) => _bits.add(i);

  bool contains(int i) => _bits.contains(i);
}
