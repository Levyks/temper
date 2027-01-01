import 'package:test/test.dart';

/// Fails in ways that aren't the library's: with an exception of Dart's,
/// an error from a bad index, and one from a null.
int hostFails(int n) => switch (n) {
      1 => throw FormatException('host bug $n'),
      2 => <int>[][n],
      _ => (null as dynamic).length as int,
    };

/// A test failure, as `package:test` throws one.
void hostFailsTest() => fail('host test failure');
