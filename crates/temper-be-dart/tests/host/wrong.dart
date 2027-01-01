// What Dart's analyzer says of host code that leaves something out: a
// member of an interface, a case of a `sealed` one, a class of its own
// below that.
import 'package:ports/ports.dart';

class Incomplete extends Port {
  @override
  String get name => 'incomplete';
}

String shown(Frame frame) => switch (frame) { Ack() => 'ack' };

class Other implements Frame {}
